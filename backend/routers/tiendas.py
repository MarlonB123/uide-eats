# ============================================================
# UIDE Eats – Router de tiendas (público, sin autenticación)
# Endpoints: GET /api/tiendas  |  GET /api/tiendas/{id}  |  GET /api/tiendas/{id}/menu
# ============================================================

import time
from fastapi import APIRouter, HTTPException

from database import get_db, row_to_dict, rows_to_dicts

router = APIRouter(prefix="/api/tiendas", tags=["tiendas"])

# Caché en memoria para el menú: evita consultas repetidas a la BD
_menu_cache: dict = {}   # {tienda_id: {"data": ..., "ts": timestamp}}
_MENU_TTL = 120          # segundos que dura el caché


# Retorna todos los restaurantes activos
@router.get("")
def listar_tiendas():
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT establecimiento_id AS id, nombre_establecimiento AS nombre,
                   descripcion, categoria, zona, emoji, imagen_url,
                   precio_min, precio_max, activo
            FROM establecimientos
            WHERE activo = 1
            ORDER BY establecimiento_id
        """)
        rows = rows_to_dicts(cur, cur.fetchall())
        return {"total": len(rows), "tiendas": rows}
    finally:
        conn.close()


# Retorna datos de un restaurante específico
@router.get("/{id}")
def obtener_tienda(id: int):
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT establecimiento_id AS id, nombre_establecimiento AS nombre,
                   descripcion, categoria, zona, emoji, imagen_url,
                   precio_min, precio_max, activo
            FROM establecimientos
            WHERE establecimiento_id = ?
        """, (id,))
        row = row_to_dict(cur, cur.fetchone())
        if not row:
            raise HTTPException(404, "Tienda no encontrada")
        return row
    finally:
        conn.close()


# Retorna tienda + productos disponibles; usa caché de 120s para reducir carga en BD
@router.get("/{id}/menu")
def obtener_menu(id: int):
    cached = _menu_cache.get(id)
    if cached and (time.time() - cached["ts"]) < _MENU_TTL:
        return cached["data"]

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("""
            SELECT establecimiento_id AS id, nombre_establecimiento AS nombre,
                   descripcion, categoria, zona, emoji, imagen_url,
                   precio_min, precio_max, activo
            FROM establecimientos
            WHERE establecimiento_id = ?
        """, (id,))
        tienda = row_to_dict(cur, cur.fetchone())
        if not tienda:
            raise HTTPException(404, "Tienda no encontrada")

        # Solo productos disponibles, ordenados por categoría
        cur.execute("""
            SELECT pr.producto_id AS id, pr.nombre_producto AS nombre,
                   pr.descripcion, pr.precio, pr.disponible,
                   c.nombre_categoria AS categoria, pr.imagen_url
            FROM productos pr
            LEFT JOIN categorias c ON pr.categoria_id = c.categoria_id
            WHERE pr.establecimiento_id = ? AND pr.disponible = 1
            ORDER BY c.nombre_categoria, pr.nombre_producto
        """, (id,))
        items = rows_to_dicts(cur, cur.fetchall())
        result = {"tienda": tienda, "items": items}

        # Guardar en caché con timestamp actual
        _menu_cache[id] = {"data": result, "ts": time.time()}
        return result
    finally:
        conn.close()
