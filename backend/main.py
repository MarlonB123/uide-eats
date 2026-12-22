# ============================================================
# UIDE Eats – Punto de entrada de la API
# Framework: FastAPI | Servidor: Uvicorn | Contenedor: Docker (EC2)
# ============================================================

import pyodbc
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import get_db
from routers import auth, tiendas, pedidos, admin, repartidor, rest_admin, usuarios

app = FastAPI(title="UIDE Eats – API", version="3.0.0")

# Permite peticiones desde cualquier origen (S3, localhost, etc.)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Registro de routers por módulo ────────────────────────────
# Cada router agrupa los endpoints de su dominio con su prefijo /api/...
app.include_router(auth.router)        # /api/auth
app.include_router(tiendas.router)     # /api/tiendas
app.include_router(pedidos.router)     # /api/pedidos
app.include_router(admin.router)       # /api/admin
app.include_router(repartidor.router)  # /api/repartidor
app.include_router(rest_admin.router)  # /api/rest-admin
app.include_router(usuarios.router)    # /api/usuarios


# ── Verificación de conexión al arrancar ──────────────────────
@app.on_event("startup")
def startup():
    """Verifica la conexión a SQL Server al arrancar."""
    try:
        conn = get_db()
        conn.close()
    except pyodbc.Error as e:
        raise RuntimeError(f"No se pudo conectar a SQL Server: {e}")


# ── Health check – estado general del sistema ─────────────────
# Retorna conteos de tablas clave y lista de objetos de la BD
@app.get("/health")
def health():
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT COUNT(*) FROM establecimientos")
        establecimientos = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM usuarios")
        usuarios_count = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM pedidos")
        pedidos_count = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM v_catalogo_activo")
        productos = cur.fetchone()[0]
        return {
            "status":   "ok",
            "servicio": "UIDE Eats API",
            "version":  "3.0.0",
            "base_datos": "Amazon RDS SQL Server",
            "tablas": {
                "establecimientos": establecimientos,
                "usuarios":         usuarios_count,
                "pedidos":          pedidos_count,
                "productos_activos": productos,
            },
            "vistas": [
                "v_pedidos_completos",
                "v_catalogo_activo",
                "v_resumen_tiendas",
                "v_pedidos_cliente",
                "v_pedidos_repartidor",
                "v_pedidos_rest_admin",
            ],
            "stored_procedures": [
                "sp_crear_pedido_completo",
                "sp_actualizar_estado_pedido",
                "sp_tomar_pedido",
                "sp_resumen_estadisticas",
            ],
            "triggers": [
                "tr_validar_estado",
                "tr_proteger_pedido_entregado",
            ],
        }
    finally:
        conn.close()
