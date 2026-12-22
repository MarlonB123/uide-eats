# ============================================================
# UIDE Eats – Esquemas de validación (Pydantic)
# Define la estructura esperada en el cuerpo de cada request
# ============================================================

from pydantic import BaseModel
from typing import Optional, List


# ── Autenticación ─────────────────────────────────────────────
class LoginReq(BaseModel):
    email: str
    password: str


class RegisterReq(BaseModel):
    nombre: str
    apellido: Optional[str] = None
    email: str
    telefono: Optional[str] = None
    password: str
    rol_id: int = 1          # 1=cliente, 2=repartidor
    cedula: Optional[str] = None  # obligatoria solo para repartidores


# ── Perfil de usuario ─────────────────────────────────────────
class UsuarioUpdate(BaseModel):
    nombre: Optional[str] = None
    apellido: Optional[str] = None
    telefono: Optional[str] = None


# ── Pedidos ───────────────────────────────────────────────────
class ItemPedido(BaseModel):
    nombre: str
    precio: float
    cantidad: int
    restaurante_id: int
    restaurante_nombre: str


class PedidoCreate(BaseModel):
    usuario_id: Optional[int] = None  # ignorado; se extrae del JWT
    items: List[ItemPedido]
    metodo_pago: str = "efectivo"
    direccion_entrega: Optional[str] = "Campus UIDE"
    notas: Optional[str] = None


class EstadoUpdate(BaseModel):
    estado: str  # solicitado | en preparación | en camino | entregado


# ── Administración ────────────────────────────────────────────
class TiendaUpdate(BaseModel):
    nombre: Optional[str] = None
    descripcion: Optional[str] = None
    activo: Optional[int] = None


class ProductoUpdate(BaseModel):
    nombre: Optional[str] = None
    precio: Optional[float] = None
    disponible: Optional[int] = None
    descripcion: Optional[str] = None


class ProductoCreate(BaseModel):
    tienda_id: int
    nombre: str
    descripcion: Optional[str] = None
    precio: float
    categoria: Optional[str] = None
    imagen_url: Optional[str] = None


# ── Conversión de rol ─────────────────────────────────────────
class ConvertirRepartidorReq(BaseModel):
    cedula: str  # cédula ecuatoriana de 10 dígitos
