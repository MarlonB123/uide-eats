# UIDE Eats

Plataforma de pedidos de comida para un campus universitario. Los estudiantes piden en los locales del campus y otros estudiantes hacen las entregas.

Proyecto académico de la carrera de Ingeniería en Sistemas de la Información, Universidad Internacional del Ecuador (UIDE), 2026.

## Qué hace

Hay cuatro tipos de usuario:

- **Cliente:** ve los locales, arma su carrito, hace pedidos y sigue su estado
- **Repartidor:** ve los pedidos disponibles, los toma y los entrega
- **Administrador de restaurante:** maneja los productos y pedidos de su local
- **Administrador general:** maneja locales, productos y pedidos de toda la plataforma

## Tecnologías

- Backend: Python, FastAPI, JWT y bcrypt
- Base de datos: SQL Server
- Frontend: HTML, CSS y JavaScript
- Despliegue del proyecto: Docker, Amazon EC2, S3 y RDS

## Base de datos

Es la parte central del proyecto. Los scripts están en `backend/sql/` y se ejecutan en orden:

| Script | Contenido |
|---|---|
| `01_schema` | 9 tablas y 6 vistas |
| `02_seed` | Datos de prueba ficticios |
| `03_indexes` | 6 índices para las consultas más usadas |
| `04_triggers` | 2 triggers: validan el estado y protegen los pedidos entregados |
| `05_stored_procedures` | 4 procedimientos: crear pedido, cambiar estado, tomar pedido y estadísticas |
| `06_security` | Permisos: la aplicación no puede escribir directo en pedidos ni pagos, solo por procedimientos |

## Cómo ejecutarlo

1. Crear una base `uide_eats` en SQL Server y ejecutar los scripts en orden. Antes de correr `06_security`, cambiar las claves de ejemplo.
2. Definir las variables de entorno `DB_CONN_STR` y `SECRET_KEY`. Sin `DB_CONN_STR` se usa una instancia local de SQL Server Express.
3. Iniciar el backend:

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --port 8000
```

4. Iniciar el frontend:

```bash
cd frontend/src
python -m http.server 3000
```

En Windows también se pueden usar `iniciar_backend.bat` e `iniciar_frontend.bat`.

Las cuentas de prueba están en `02_seed_sqlserver.sql` y todas usan la clave `Demo2026`.

## Autores

Marlon Benavides, Zayo Vieira y Sebastian Haro.
