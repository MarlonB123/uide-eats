# ============================================================
# UIDE Eats – Router de pedidos (clientes y admin)
# Endpoints: POST /api/pedidos  |  GET /api/pedidos  |  GET /api/pedidos/{id}
# ============================================================

import pyodbc
from typing import Optional

from fastapi import APIRouter, HTTPException, Request

from database import get_db, rows_to_dicts, pedido_con_items, sql_msg
from auth import get_current_user
from schemas import PedidoCreate

router = APIRouter(prefix="/api/pedidos", tags=["pedidos"])


# ── Crear pedido ──────────────────────────────────────────────
# Valida productos y precios desde la BD (evita manipulación desde el frontend),
# llama al SP que crea pedido + pago, luego inserta el detalle de ítems
@router.post("", status_code=201)
def crear_pedido(data: PedidoCreate, request: Request):
    payload = get_current_user(request)
    if not data.items:
        raise HTTPException(400, "El pedido debe tener al menos un producto")

    # Todos los ítems deben ser del mismo restaurante
    restaurant_ids = {item.restaurante_id for item in data.items}
    if len(restaurant_ids) > 1:
        raise HTTPException(400, "Todos los items deben ser del mismo restaurante")
    establecimiento_id = data.items[0].restaurante_id
    conn = get_db()
    try:
        cur = conn.cursor()

        # Validar precios reales desde la BD para cada ítem
        total = 0.0
        items_validados = []
        for item in data.items:
            cur.execute(
                "SELECT producto_id, precio FROM productos "
                "WHERE nombre_producto = ? AND establecimiento_id = ? AND disponible = 1",
                (item.nombre, establecimiento_id),
            )
            prod = cur.fetchone()
            if not prod:
                raise HTTPException(404, f"Producto '{item.nombre}' no disponible")
            precio_real = float(prod[1])
            subtotal    = round(precio_real * item.cantidad, 2)
            total      += subtotal
            items_validados.append({
                "producto_id": prod[0],
                "nombre":      item.nombre,
                "precio":      precio_real,
                "cantidad":    item.cantidad,
                "subtotal":    subtotal,
            })
        total = round(total, 2)

        # Resolver zona de entrega según el restaurante
        zona_id = None
        cur.execute(
            "SELECT zona FROM establecimientos WHERE establecimiento_id = ?",
            (establecimiento_id,),
        )
        est = cur.fetchone()
        if est and est[0]:
            cur.execute(
                "SELECT zona_id FROM zonas_entrega WHERE nombre_zona = ? AND activa = 1",
                (est[0],),
            )
            z = cur.fetchone()
            if z:
                zona_id = z[0]

        # SP crea el pedido en estado 'solicitado' y registra el pago
        cur.execute(
            "EXEC sp_crear_pedido_completo ?, ?, ?, ?, ?, ?, ?",
            (payload["id"], establecimiento_id, zona_id,
             data.metodo_pago, data.direccion_entrega, total, data.notas),
        )
        pedido_id = cur.fetchone()[0]

        # Insertar ítems del pedido en la misma transacción
        for item in items_validados:
            cur.execute(
                "INSERT INTO detalle_pedido "
                "(pedido_id, producto_id, nombre, precio_unitario, cantidad, subtotal) "
                "VALUES (?, ?, ?, ?, ?, ?)",
                (pedido_id, item["producto_id"], item["nombre"],
                 item["precio"], item["cantidad"], item["subtotal"]),
            )

        conn.commit()
        return {"mensaje": "Pedido creado exitosamente", "pedido": pedido_con_items(conn, pedido_id)}

    except HTTPException:
        conn.rollback()
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(400, sql_msg(e))
    finally:
        conn.close()


# ── Listar pedidos ────────────────────────────────────────────
# Clientes ven solo sus pedidos (filtrado por comprador_id via vista)
# Administradores pueden ver los de cualquier usuario
@router.get("")
def listar_pedidos(request: Request, usuario_id: Optional[int] = None):
    payload = get_current_user(request)
    conn = get_db()
    try:
        cur = conn.cursor()

        if payload.get("rol_id") == 3:
            query_uid = usuario_id  # admin puede consultar por cualquier usuario
        else:
            query_uid = payload["id"]  # clientes solo ven los suyos

        if query_uid:
            cur.execute(
                "SELECT id FROM v_pedidos_cliente "
                "WHERE comprador_id = ? ORDER BY fecha_creacion DESC",
                (query_uid,),
            )
        else:
            cur.execute("SELECT pedido_id AS id FROM pedidos ORDER BY fecha_pedido DESC")

        ids      = [r[0] for r in cur.fetchall()]
        resultado = [p for p in (pedido_con_items(conn, pid) for pid in ids) if p is not None]
        return {"total": len(resultado), "pedidos": resultado}
    finally:
        conn.close()


# ── Obtener pedido específico ─────────────────────────────────
# Verifica que el usuario tenga permiso de ver ese pedido según su rol
@router.get("/{id}")
def obtener_pedido(id: int, request: Request):
    payload = get_current_user(request)
    conn = get_db()
    try:
        pedido = pedido_con_items(conn, id)
        if not pedido:
            raise HTTPException(404, "Pedido no encontrado")
        rol = payload.get("rol_id")
        if rol == 3:
            pass  # administrador ve todos los pedidos
        elif rol == 4:
            if pedido.get("tienda_id") != payload.get("establecimiento_id"):
                raise HTTPException(403, "No autorizado para ver este pedido")
        elif pedido.get("usuario_id") != payload["id"]:
            raise HTTPException(403, "No autorizado para ver este pedido")
        return pedido
    finally:
        conn.close()
