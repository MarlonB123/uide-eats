# ============================================================
# UIDE Eats – Router de autenticación
# Endpoints: POST /api/auth/login  |  POST /api/auth/register
# ============================================================

import pyodbc
from fastapi import APIRouter, HTTPException

from database import get_db, row_to_dict
from auth import verify_password, hash_password, crear_token
from schemas import LoginReq, RegisterReq

router = APIRouter(prefix="/api/auth", tags=["auth"])


# ── Login ─────────────────────────────────────────────────────
# Verifica email y contraseña; retorna JWT con datos del usuario
@router.post("/login")
def login(data: LoginReq):
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT * FROM usuarios WHERE email = ?", (data.email,))
        u = row_to_dict(cur, cur.fetchone())
        if not u or not verify_password(data.password, u["contrasena_hash"]):
            raise HTTPException(401, "Email o contraseña incorrectos")
        est_id = u.get("establecimiento_id")
        return {
            "mensaje": "Login exitoso",
            "token":   crear_token(u["usuario_id"], u["email"], u["rol_id"], est_id),
            "usuario": {
                "id":                u["usuario_id"],
                "nombre":            u["nombre"],
                "email":             u["email"],
                "rol_id":            u["rol_id"],
                "establecimiento_id": est_id,
            },
        }
    finally:
        conn.close()


# ── Registro ──────────────────────────────────────────────────
# Crea el usuario en la BD; solo permite rol 1 (cliente) o 2 (repartidor)
# La cédula es obligatoria y validada si el rol es repartidor
@router.post("/register", status_code=201)
def register(data: RegisterReq):
    if data.rol_id not in (1, 2):
        raise HTTPException(400, "rol_id debe ser 1 (cliente) o 2 (repartidor)")
    if data.rol_id == 2:
        if not data.cedula:
            raise HTTPException(400, "La cédula es obligatoria para repartidores")
        if not data.cedula.isdigit() or len(data.cedula) != 10:
            raise HTTPException(400, "La cédula debe tener exactamente 10 dígitos")

    conn = get_db()
    try:
        cur = conn.cursor()
        # Verificar que el email no esté ya registrado
        cur.execute("SELECT usuario_id FROM usuarios WHERE email = ?", (data.email,))
        if cur.fetchone():
            raise HTTPException(409, "El correo ya está registrado")

        # Insertar usuario con contraseña hasheada
        cur.execute(
            "INSERT INTO usuarios "
            "(rol_id, cedula, nombre, apellido, email, telefono, contrasena_hash) "
            "OUTPUT INSERTED.usuario_id "
            "VALUES (?,?,?,?,?,?,?)",
            (data.rol_id, data.cedula, data.nombre, data.apellido,
             data.email, data.telefono, hash_password(data.password)),
        )
        uid = cur.fetchone()[0]
        conn.commit()
        return {
            "mensaje": "Registro exitoso",
            "token":   crear_token(uid, data.email, data.rol_id),
            "usuario": {
                "id":                uid,
                "nombre":            data.nombre,
                "email":             data.email,
                "rol_id":            data.rol_id,
                "establecimiento_id": None,
            },
        }
    except HTTPException:
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(500, f"Error de base de datos: {e.args[1] if len(e.args) > 1 else str(e)}")
    finally:
        conn.close()
