# ============================================================
# UIDE Eats – Módulo de autenticación
# Maneja hashing de contraseñas, generación y validación de JWT
# ============================================================

import os
import secrets
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import HTTPException, Request
from jose import jwt
from passlib.context import CryptContext

# Clave secreta y algoritmo para firmar los tokens JWT
# Si no se define SECRET_KEY se genera una temporal: los tokens dejan de servir al reiniciar
SECRET_KEY = os.environ.get("SECRET_KEY") or secrets.token_hex(32)
ALGORITHM  = "HS256"

# Contexto de hashing con bcrypt
_pwd_ctx = CryptContext(schemes=["bcrypt"], deprecated="auto")


def hash_password(password: str) -> str:
    return _pwd_ctx.hash(password)


def verify_password(plain: str, hashed: str) -> bool:
    return _pwd_ctx.verify(plain, hashed)


# Genera un JWT con los datos del usuario; expira en 24 horas
def crear_token(uid: int, email: str, rol_id: int = 1,
                est_id: Optional[int] = None) -> str:
    payload = {
        "id":     uid,
        "email":  email,
        "rol_id": rol_id,
        "exp":    datetime.now(timezone.utc) + timedelta(hours=24),
    }
    # Solo se incluye establecimiento_id para admins de restaurante (rol 4)
    if est_id:
        payload["establecimiento_id"] = est_id
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


# Extrae y valida el token del header Authorization
def get_current_user(request: Request) -> dict:
    auth = request.headers.get("Authorization", "")
    if not auth.startswith("Bearer "):
        raise HTTPException(401, "No autorizado")
    try:
        return jwt.decode(auth[7:], SECRET_KEY, algorithms=[ALGORITHM])
    except Exception:
        raise HTTPException(401, "Token inválido o expirado")


# Guards de rol: bloquean el acceso si el usuario no tiene el rol requerido
def require_admin(request: Request) -> dict:
    payload = get_current_user(request)
    if payload.get("rol_id") != 3:
        raise HTTPException(403, "Acceso restringido a administradores")
    return payload


def require_repartidor(request: Request) -> dict:
    payload = get_current_user(request)
    if payload.get("rol_id") != 2:
        raise HTTPException(403, "Acceso restringido a repartidores")
    return payload
