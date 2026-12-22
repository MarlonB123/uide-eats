# ============================================================
# UIDE Eats – Router del administrador de restaurante (rol_id = 4)
# Endpoints: pedidos del local, cambio de estado, gestión de productos
# Solo accede a los datos de su propio establecimiento
# ============================================================

import pyodbc
from fastapi import APIRouter, HTTPException, Request

from database import get_db, row_to_dict, rows_to_dicts, pedido_con_items, sql_msg
from auth import get_current_user
from schemas import EstadoUpdate, ProductoCreate, ProductoUpdate

router = APIRouter(prefix="/api/rest-admin", tags=["rest-admin"])


# Verifica rol y extrae el establecimiento_id del token JWT
def _require_rest_admin(request: Request) -> tuple:
    payload = get_current_user(request)
    if payload.get("rol_id") != 4:
        raise HTTPException(403, "Acceso restringido a administradores de restaurante")
    est_id  = payload.get("establecimiento_id")
    if not est_id:
        raise HTTPException(403, "Tu cuenta no tiene un restaurante asignado")
    return payload, est_id


# ── Pedidos ───────────────────────────────────────────────────

# Retorna todos los pedidos del establecimiento usando la vista filtrada por rol
@router.get("/pedidos")
def rest_admin_pedidos(request: Request):
    _, est_id = _require_rest_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT id, cliente_nombre, cliente_email, fecha_creacion
            FROM v_pedidos_rest_admin
            WHERE establecimiento_id = ?
            ORDER BY fecha_creacion DESC
        """, (est_id,))
        rows = rows_to_dicts(cur, cur.fetchall())
        resultado = []
        for row in rows:
            p = pedido_con_items(conn, row["id"])
            if p:
                p["cliente_nombre"] = row["cliente_nombre"]
                p["cliente_email"]  = row["cliente_email"]
                resultado.append(p)
        return resultado
    finally:
        conn.close()


# Cambia el estado de un pedido; verifica que pertenezca al restaurante antes de modificar
@router.put("/pedidos/{id}/estado")
def rest_admin_actualizar_estado(id: int, data: EstadoUpdate, request: Request):
    _, est_id = _require_rest_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        # Seguridad: impedir modificar pedidos de otro restaurante
        cur.execute(
            "SELECT establecimiento_id FROM pedidos WHERE pedido_id = ?", (id,)
        )
        row = cur.fetchone()
        if not row or row[0] != est_id:
            raise HTTPException(403, "No puedes modificar pedidos de otro restaurante")

        cur.execute("EXEC sp_actualizar_estado_pedido ?, ?", (id, data.estado))
        conn.commit()
        return {"mensaje": f"Estado actualizado a '{data.estado}'",
                "pedido":  pedido_con_items(conn, id)}
    except HTTPException:
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(400, sql_msg(e))
    finally:
        conn.close()


# ── Productos ─────────────────────────────────────────────────

# Retorna los productos del restaurante del admin autenticado
@router.get("/productos")
def rest_admin_productos(request: Request):
    _, est_id = _require_rest_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT pr.producto_id AS id, pr.nombre_producto AS nombre,
                   pr.descripcion, pr.precio, pr.disponible,
                   c.nombre_categoria AS categoria
            FROM productos pr
            LEFT JOIN categorias c ON pr.categoria_id = c.categoria_id
            WHERE pr.establecimiento_id = ?
            ORDER BY c.nombre_categoria, pr.nombre_producto
        """, (est_id,))
        return rows_to_dicts(cur, cur.fetchall())
    finally:
        conn.close()


# Crea un nuevo producto para el restaurante; crea la categoría si no existe
@router.post("/productos", status_code=201)
def rest_admin_crear_producto(data: ProductoCreate, request: Request):
    _, est_id = _require_rest_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        categoria_id = None
        if data.categoria:
            cur.execute(
                "SELECT categoria_id FROM categorias WHERE nombre_categoria = ?",
                (data.categoria,),
            )
            row = cur.fetchone()
            if row:
                categoria_id = row[0]
            else:
                cur.execute(
                    "INSERT INTO categorias (nombre_categoria) OUTPUT INSERTED.categoria_id VALUES (?)",
                    (data.categoria,),
                )
                categoria_id = cur.fetchone()[0]

        cur.execute(
            "INSERT INTO productos "
            "(establecimiento_id, categoria_id, nombre_producto, descripcion, precio, imagen_url) "
            "OUTPUT INSERTED.producto_id "
            "VALUES (?, ?, ?, ?, ?, ?)",
            (est_id, categoria_id, data.nombre, data.descripcion, data.precio, data.imagen_url),
        )
        pid = cur.fetchone()[0]
        conn.commit()

        cur.execute("""
            SELECT pr.producto_id AS id, pr.nombre_producto AS nombre,
                   pr.descripcion, pr.precio, pr.disponible,
                   c.nombre_categoria AS categoria
            FROM productos pr
            LEFT JOIN categorias c ON pr.categoria_id = c.categoria_id
            WHERE pr.producto_id = ?
        """, (pid,))
        return row_to_dict(cur, cur.fetchone())
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(500, sql_msg(e))
    finally:
        conn.close()


# Actualiza precio, disponibilidad u otros campos del producto
# Verifica que el producto pertenezca al restaurante del admin
@router.put("/productos/{id}")
def rest_admin_actualizar_producto(id: int, data: ProductoUpdate, request: Request):
    _, est_id = _require_rest_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        # Seguridad: impedir modificar productos de otro restaurante
        cur.execute(
            "SELECT establecimiento_id FROM productos WHERE producto_id = ?", (id,)
        )
        pr = cur.fetchone()
        if not pr or pr[0] != est_id:
            raise HTTPException(403, "No puedes modificar productos de otro restaurante")

        campos, vals = [], []
        if data.nombre is not None:
            campos.append("nombre_producto = ?"); vals.append(data.nombre)
        if data.precio is not None:
            campos.append("precio = ?");          vals.append(data.precio)
        if data.disponible is not None:
            campos.append("disponible = ?");      vals.append(data.disponible)
        if data.descripcion is not None:
            campos.append("descripcion = ?");     vals.append(data.descripcion)
        if campos:
            vals.append(id)
            cur.execute(
                f"UPDATE productos SET {', '.join(campos)} WHERE producto_id = ?", vals
            )
            conn.commit()

        cur.execute("""
            SELECT pr.producto_id AS id, pr.nombre_producto AS nombre,
                   pr.descripcion, pr.precio, pr.disponible,
                   c.nombre_categoria AS categoria
            FROM productos pr
            LEFT JOIN categorias c ON pr.categoria_id = c.categoria_id
            WHERE pr.producto_id = ?
        """, (id,))
        row = row_to_dict(cur, cur.fetchone())
        if not row:
            raise HTTPException(404, "Producto no encontrado")
        return row
    finally:
        conn.close()
