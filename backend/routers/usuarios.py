# ============================================================
# UIDE Eats – Router de usuarios
# Endpoints: ver perfil, editar perfil, convertir a repartidor, volver a cliente
# ============================================================

import pyodbc
from fastapi import APIRouter, HTTPException, Request

from database import get_db, row_to_dict
from auth import get_current_user, crear_token
from schemas import UsuarioUpdate, ConvertirRepartidorReq

router = APIRouter(prefix="/api/usuarios", tags=["usuarios"])


# Retorna datos del perfil; un usuario solo puede ver el suyo (excepto admins)
@router.get("/{id}")
def obtener_usuario(id: int, request: Request):
    payload = get_current_user(request)
    if payload.get("rol_id") != 3 and payload["id"] != id:
        raise HTTPException(403, "No autorizado")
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


# Actualiza nombre, apellido o teléfono del usuario
@router.put("/{id}")
def actualizar_usuario(id: int, data: UsuarioUpdate, request: Request):
    payload = get_current_user(request)
    if payload.get("rol_id") != 3 and payload["id"] != id:
        raise HTTPException(403, "No autorizado")
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT usuario_id FROM usuarios WHERE usuario_id = ?", (id,))
        if not cur.fetchone():
            raise HTTPException(404, "Usuario no encontrado")

        # Solo actualiza los campos que vienen en el request
        campos, vals = [], []
        if data.nombre is not None:
            campos.append("nombre = ?");   vals.append(data.nombre)
        if data.apellido is not None:
            campos.append("apellido = ?"); vals.append(data.apellido)
        if data.telefono is not None:
            campos.append("telefono = ?"); vals.append(data.telefono)
        if campos:
            vals.append(id)
            cur.execute(
                f"UPDATE usuarios SET {', '.join(campos)} WHERE usuario_id = ?", vals
            )
            conn.commit()

        cur.execute("""
            SELECT usuario_id AS id, nombre, apellido, email, telefono,
                   CONVERT(NVARCHAR(20), fecha_registro, 120) AS created_at
            FROM usuarios WHERE usuario_id = ?
        """, (id,))
        return {"mensaje": "Perfil actualizado", "usuario": row_to_dict(cur, cur.fetchone())}
    finally:
        conn.close()


# Cambia rol_id de 1 (cliente) a 2 (repartidor); requiere cédula válida
# Retorna un nuevo token con el rol actualizado para que el frontend redirija
@router.post("/{id}/convertir-repartidor", status_code=200)
def convertir_repartidor(id: int, data: ConvertirRepartidorReq, request: Request):
    payload = get_current_user(request)
    if payload["id"] != id:
        raise HTTPException(403, "No autorizado")
    if payload.get("rol_id") != 1:
        raise HTTPException(400, "Solo los clientes pueden convertirse en repartidores")
    if not data.cedula or not data.cedula.isdigit() or len(data.cedula) != 10:
        raise HTTPException(400, "La cédula debe tener exactamente 10 dígitos")

    conn = get_db()
    try:
        cur = conn.cursor()
        # Verificar que la cédula no esté ya registrada en otra cuenta
        cur.execute(
            "SELECT usuario_id FROM usuarios WHERE cedula = ? AND usuario_id != ?",
            (data.cedula, id),
        )
        if cur.fetchone():
            raise HTTPException(409, "Esa cédula ya está registrada en otra cuenta")

        cur.execute(
            "UPDATE usuarios SET rol_id = 2, cedula = ? WHERE usuario_id = ?",
            (data.cedula, id),
        )
        conn.commit()

        cur.execute(
            "SELECT nombre, email FROM usuarios WHERE usuario_id = ?", (id,)
        )
        row = cur.fetchone()
        nuevo_token = crear_token(id, row[1], 2)
        return {
            "mensaje": "¡Ahora eres repartidor! Redirigiendo...",
            "token": nuevo_token,
            "usuario": {
                "id":                id,
                "nombre":            row[0],
                "email":             row[1],
                "rol_id":            2,
                "establecimiento_id": None,
            },
        }
    except HTTPException:
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(500, e.args[1] if len(e.args) > 1 else str(e))
    finally:
        conn.close()


# Revierte el rol de repartidor a cliente al cerrar sesión desde el panel repartidor
# Emite un nuevo token con rol_id=1 para que el siguiente login vaya a index
@router.post("/{id}/volver-cliente", status_code=200)
def volver_cliente(id: int, request: Request):
    payload = get_current_user(request)
    if payload["id"] != id:
        raise HTTPException(403, "No autorizado")
    if payload.get("rol_id") != 2:
        raise HTTPException(400, "Solo los repartidores pueden volver a ser clientes")
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("UPDATE usuarios SET rol_id = 1 WHERE usuario_id = ?", (id,))
        conn.commit()
        cur.execute("SELECT nombre, email FROM usuarios WHERE usuario_id = ?", (id,))
        row = cur.fetchone()
        nuevo_token = crear_token(id, row[1], 1)
        return {"mensaje": "Rol restablecido a cliente", "token": nuevo_token}
    except HTTPException:
        raise
    except pyodbc.Error as e:
        conn.rollback()
        raise HTTPException(500, str(e))
    finally:
        conn.close()
