# ============================================================
# UIDE Eats – Router del repartidor
# Endpoints: pedidos disponibles, tomar pedido, actualizar estado, historial
# Acceso restringido a usuarios con rol_id = 2
# ============================================================

import pyodbc
from fastapi import APIRouter, HTTPException, Request

from database import get_db, rows_to_dicts, pedido_con_items, sql_msg
from auth import require_repartidor
from schemas import EstadoUpdate

router = APIRouter(prefix="/api/repartidor", tags=["repartidor"])


# Retorna pedidos en estado 'solicitado' sin repartidor asignado
@router.get("/pedidos-disponibles")
def pedidos_disponibles(request: Request):
    payload = require_repartidor(request)
    conn = get_db()
    try:
        cur = conn.cursor()
        # Usa la vista filtrada: solo pedidos sin entregador y estado solicitado
        cur.execute("""
            SELECT id, tienda_nombre, tienda_emoji, tienda_zona,
                   cliente_nombre, fecha_creacion
            FROM v_pedidos_repartidor
            WHERE entregador_id IS NULL AND estado = N'solicitado'
            ORDER BY fecha_creacion ASC
        """)
        rows = rows_to_dicts(cur, cur.fetchall())
        resultado = []
        for row in rows:
            p = pedido_con_items(conn, row["id"])
            if p:
                p["tienda_zona"]    = row.get("tienda_zona")
                p["cliente_nombre"] = row.get("cliente_nombre")
                resultado.append(p)
        return resultado
    finally:
        conn.close()


# Asigna el repartidor al pedido vía SP; protege contra doble asignación
@router.post("/pedidos/{id}/tomar")
def tomar_pedido(id: int, request: Request):
    payload = require_repartidor(request)
    uid = payload["id"]
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("EXEC sp_tomar_pedido ?, ?", (id, uid))
        conn.commit()
        return pedido_con_items(conn, id)
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(400, sql_msg(e))
    finally:
        conn.close()


# Actualiza el estado del pedido; solo el repartidor asignado puede hacerlo
@router.put("/pedidos/{id}/estado")
def actualizar_estado(id: int, data: EstadoUpdate, request: Request):
    payload = require_repartidor(request)
    uid = payload["id"]
    conn = get_db()
    try:
        cur = conn.cursor()
        # Verificar que el pedido fue asignado a este repartidor
        cur.execute(
            "SELECT entregador_id FROM pedidos WHERE pedido_id = ?", (id,)
        )
        row = cur.fetchone()
        if not row:
            raise HTTPException(404, "Pedido no encontrado")
        if row[0] != uid:
            raise HTTPException(403, "Este pedido no te fue asignado")

        # Cambio de estado pasa por el SP (único punto de UPDATE en pedidos)
        cur.execute("EXEC sp_actualizar_estado_pedido ?, ?", (id, data.estado))
        conn.commit()
        return pedido_con_items(conn, id)
    except HTTPException:
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(400, sql_msg(e))
    finally:
        conn.close()


# Historial de entregas del repartidor autenticado
@router.get("/mis-entregas")
def mis_entregas(request: Request):
    payload = require_repartidor(request)
    uid = payload["id"]
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT pedido_id AS id FROM pedidos "
            "WHERE entregador_id = ? ORDER BY fecha_pedido DESC",
            (uid,),
        )
        ids      = [r[0] for r in cur.fetchall()]
        resultado = [p for pid in ids if (p := pedido_con_items(conn, pid))]
        return resultado
    finally:
        conn.close()
