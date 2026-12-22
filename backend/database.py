# ============================================================
# UIDE Eats – Módulo de conexión a la base de datos
# Motor: SQL Server Express en Amazon RDS
# ============================================================

import pyodbc
import os
from decimal import Decimal
from typing import Optional

# Cadena de conexión: se toma de variable de entorno en producción (Docker)
CONN_STR = os.environ.get(
    "DB_CONN_STR",
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost\\SQLEXPRESS;"
    "DATABASE=uide_eats;"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)


# Limpia el mensaje técnico de un error de SQL Server
# Extrae solo el texto legible, eliminando prefijos como [SQL Server] y sufijos como (50000)
def sql_msg(e: "pyodbc.Error") -> str:
    import re
    raw = e.args[1] if len(e.args) > 1 else str(e)
    idx = raw.rfind("]")
    msg = raw[idx + 1:].strip() if idx != -1 else raw
    msg = re.sub(r'(\s*\(\w+\))+\s*$', '', msg).strip()
    return msg


# Abre una conexión nueva con autocommit desactivado (transacciones manuales)
def get_db() -> pyodbc.Connection:
    conn = pyodbc.connect(CONN_STR)
    conn.autocommit = False
    return conn


# Convierte tipos SQL Server a tipos serializables por JSON
def _val(v):
    if isinstance(v, Decimal):
        return float(v)
    return v


# Convierte una fila del cursor a diccionario usando los nombres de columna
def row_to_dict(cursor, row) -> Optional[dict]:
    if row is None:
        return None
    return {desc[0]: _val(val) for desc, val in zip(cursor.description, row)}


# Convierte múltiples filas a lista de diccionarios
def rows_to_dicts(cursor, rows) -> list:
    if not rows:
        return []
    cols = [desc[0] for desc in cursor.description]
    return [{col: _val(val) for col, val in zip(cols, row)} for row in rows]


# Construye el objeto completo de un pedido con sus ítems
# Usado por todos los routers para devolver la misma estructura consistente
def pedido_con_items(conn: pyodbc.Connection, pedido_id: int) -> Optional[dict]:
    cur = conn.cursor()
    # Cabecera del pedido con datos del restaurante y método de pago
    cur.execute("""
        SELECT
            p.pedido_id              AS id,
            p.estado,
            p.total,
            pa.metodo_pago,
            p.direccion_detalle      AS direccion_entrega,
            p.notas,
            CONVERT(NVARCHAR(20), p.fecha_pedido, 120) AS fecha_creacion,
            p.comprador_id           AS usuario_id,
            p.establecimiento_id     AS tienda_id,
            e.nombre_establecimiento AS tienda_nombre,
            e.emoji                  AS tienda_emoji,
            e.numero_cuenta          AS tienda_cuenta
        FROM pedidos p
        JOIN establecimientos e ON p.establecimiento_id = e.establecimiento_id
        LEFT JOIN pagos pa       ON pa.pedido_id        = p.pedido_id
        WHERE p.pedido_id = ?
    """, (pedido_id,))
    row = cur.fetchone()
    if not row:
        return None
    p = row_to_dict(cur, row)

    # Ítems del pedido (nombre guardado como texto para preservar historial)
    cur.execute("""
        SELECT detalle_id AS id, pedido_id, producto_id,
               nombre, precio_unitario AS precio, cantidad, subtotal
        FROM detalle_pedido
        WHERE pedido_id = ?
    """, (pedido_id,))
    p["items"] = rows_to_dicts(cur, cur.fetchall())
    return p
