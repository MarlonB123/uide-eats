-- Índices para acelerar las consultas más frecuentes de la aplicación
-- El PRIMARY KEY de cada tabla ya crea su índice clustered; aquí solo
-- agregamos non-clustered en las columnas que más se filtran

-- pedidos: buscar por cliente es el endpoint que más se llama
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_pedidos_comprador_id' AND object_id = OBJECT_ID('pedidos')
)
CREATE NONCLUSTERED INDEX IX_pedidos_comprador_id
    ON pedidos (comprador_id)
    INCLUDE (estado, total, fecha_pedido, establecimiento_id);
GO

-- pedidos: el panel de repartidor y de admin filtran por estado constantemente
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_pedidos_estado' AND object_id = OBJECT_ID('pedidos')
)
CREATE NONCLUSTERED INDEX IX_pedidos_estado
    ON pedidos (estado)
    INCLUDE (comprador_id, total, fecha_pedido, establecimiento_id, entregador_id);
GO

-- productos: cargar el menú de un restaurante es lo primero que pasa al abrir la página
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_productos_establecimiento_id' AND object_id = OBJECT_ID('productos')
)
CREATE NONCLUSTERED INDEX IX_productos_establecimiento_id
    ON productos (establecimiento_id)
    INCLUDE (nombre_producto, precio, disponible, categoria_id, descripcion);
GO

-- productos: soporta el buscador del frontend
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_productos_nombre' AND object_id = OBJECT_ID('productos')
)
CREATE NONCLUSTERED INDEX IX_productos_nombre
    ON productos (nombre_producto)
    INCLUDE (precio, disponible, establecimiento_id);
GO

-- usuarios: el login busca siempre por email, es la consulta más sensible del sistema
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_usuarios_email' AND object_id = OBJECT_ID('usuarios')
)
CREATE NONCLUSTERED INDEX IX_usuarios_email
    ON usuarios (email)
    INCLUDE (contrasena_hash, rol_id, nombre, establecimiento_id);
GO

-- detalle_pedido: cargar los items de un pedido al ver su historial
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_detalle_pedido_id' AND object_id = OBJECT_ID('detalle_pedido')
)
CREATE NONCLUSTERED INDEX IX_detalle_pedido_id
    ON detalle_pedido (pedido_id)
    INCLUDE (nombre, precio_unitario, cantidad, subtotal, producto_id);
GO
