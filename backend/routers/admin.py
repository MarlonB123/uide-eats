# ============================================================
# UIDE Eats – Router del administrador global (rol_id = 3)
# Acceso total: gestión de tiendas, productos, pedidos y usuarios
# ============================================================

import pyodbc
from typing import Optional

from fastapi import APIRouter, HTTPException, Request

from database import get_db, row_to_dict, rows_to_dicts, pedido_con_items, sql_msg
from auth import require_admin
from schemas import EstadoUpdate, TiendaUpdate, ProductoCreate, ProductoUpdate

router = APIRouter(prefix="/api/admin", tags=["admin"])


# ── Establecimientos ──────────────────────────────────────────

# Retorna todos los restaurantes (activos e inactivos)
@router.get("/tiendas")
def admin_tiendas(request: Request):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT establecimiento_id AS id, nombre_establecimiento AS nombre,
                   descripcion, categoria, zona, emoji, imagen_url,
                   precio_min, precio_max, activo
            FROM establecimientos
            ORDER BY establecimiento_id
        """)
        return rows_to_dicts(cur, cur.fetchall())
    finally:
        conn.close()


# Actualiza nombre, descripción o estado activo de un restaurante
@router.put("/tiendas/{id}")
def admin_actualizar_tienda(id: int, data: TiendaUpdate, request: Request):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        campos, vals = [], []
        if data.nombre is not None:
            campos.append("nombre_establecimiento = ?"); vals.append(data.nombre)
        if data.descripcion is not None:
            campos.append("descripcion = ?");            vals.append(data.descripcion)
        if data.activo is not None:
            campos.append("activo = ?");                 vals.append(data.activo)
        if campos:
            vals.append(id)
            cur.execute(
                f"UPDATE establecimientos SET {', '.join(campos)} WHERE establecimiento_id = ?",
                vals,
            )
            conn.commit()
        cur.execute("""
            SELECT establecimiento_id AS id, nombre_establecimiento AS nombre,
                   descripcion, categoria, zona, emoji, imagen_url,
                   precio_min, precio_max, activo
            FROM establecimientos WHERE establecimiento_id = ?
        """, (id,))
        row = row_to_dict(cur, cur.fetchone())
        if not row:
            raise HTTPException(404, "Establecimiento no encontrado")
        return row
    finally:
        conn.close()


# ── Productos ─────────────────────────────────────────────────

# Retorna todos los productos; opcionalmente filtrados por tienda
@router.get("/productos")
def admin_productos(request: Request, tienda_id: Optional[int] = None):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        base = """
            SELECT pr.producto_id AS id, pr.establecimiento_id AS tienda_id,
                   pr.nombre_producto AS nombre, pr.descripcion,
                   pr.precio, pr.disponible,
                   c.nombre_categoria AS categoria,
                   e.nombre_establecimiento AS tienda_nombre
            FROM productos pr
            JOIN establecimientos e ON pr.establecimiento_id = e.establecimiento_id
            LEFT JOIN categorias c  ON pr.categoria_id       = c.categoria_id
        """
        if tienda_id:
            cur.execute(
                base + "WHERE pr.establecimiento_id = ? "
                       "ORDER BY c.nombre_categoria, pr.nombre_producto",
                (tienda_id,),
            )
        else:
            cur.execute(base + "ORDER BY e.establecimiento_id, c.nombre_categoria, pr.nombre_producto")
        return rows_to_dicts(cur, cur.fetchall())
    finally:
        conn.close()


# Crea un producto nuevo; crea la categoría si no existe
@router.post("/productos", status_code=201)
def admin_crear_producto(data: ProductoCreate, request: Request):
    require_admin(request)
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
            (data.tienda_id, categoria_id, data.nombre, data.descripcion, data.precio, data.imagen_url),
        )
        pid = cur.fetchone()[0]
        conn.commit()

        cur.execute("""
            SELECT pr.producto_id AS id, pr.establecimiento_id AS tienda_id,
                   pr.nombre_producto AS nombre, pr.descripcion, pr.precio, pr.disponible,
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


# Actualiza campos del producto (nombre, precio, disponibilidad, descripción)
@router.put("/productos/{id}")
def admin_actualizar_producto(id: int, data: ProductoUpdate, request: Request):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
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
            SELECT pr.producto_id AS id, pr.establecimiento_id AS tienda_id,
                   pr.nombre_producto AS nombre, pr.descripcion, pr.precio, pr.disponible,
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


# ── Pedidos ───────────────────────────────────────────────────

# Retorna todos los pedidos de la plataforma con datos de cliente y restaurante
@router.get("/pedidos")
def admin_pedidos(request: Request):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT id, estado, total, metodo_pago, fecha_creacion,
                   usuario_nombre, usuario_email, tienda_nombre, tienda_emoji, num_items
            FROM v_pedidos_completos
            ORDER BY fecha_creacion DESC
        """)
        resumen = rows_to_dicts(cur, cur.fetchall())
        resultado = []
        for row in resumen:
            p = pedido_con_items(conn, row["id"])
            if p:
                p["usuario_nombre"] = row["usuario_nombre"]
                p["usuario_email"]  = row["usuario_email"]
                p["num_items"]      = row["num_items"]
                resultado.append(p)
        return resultado
    finally:
        conn.close()


# Cambia el estado de cualquier pedido; pasa por el SP para mantener integridad
@router.put("/pedidos/{id}/estado")
def admin_actualizar_estado(id: int, data: EstadoUpdate, request: Request):
    require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("EXEC sp_actualizar_estado_pedido ?, ?", (id, data.estado))
        conn.commit()
        return {"mensaje": f"Estado actualizado a '{data.estado}'",
                "pedido":  pedido_con_items(conn, id)}
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(400, sql_msg(e))
    finally:
        conn.close()


# ── Usuarios ──────────────────────────────────────────────────

# Retorna datos de un usuario por ID (solo admin puede consultar cualquier usuario)
@router.get("/usuarios/{id}")
def obtener_usuario(id: int, request: Request):
    payload = require_admin(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT usuario_id AS id, nombre, apellido, email, telefono,
                   CONVERT(NVARCHAR(20), fecha_registro, 120) AS created_at, rol_id
            FROM usuarios WHERE usuario_id = ?
        """, (id,))
        row = row_to_dict(cur, cur.fetchone())
        if not row:
            raise HTTPException(404, "Usuario no encontrado")
        return row
    finally:
        conn.close()
