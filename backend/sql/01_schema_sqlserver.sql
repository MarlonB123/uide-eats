-- DDL de UIDE Eats para SQL Server
-- Crea las tablas, llaves foráneas y vistas del proyecto
-- Borrar objetos existentes antes de recrear (permite correr el script varias veces)
IF OBJECT_ID('v_pedidos_rest_admin',  'V') IS NOT NULL DROP VIEW v_pedidos_rest_admin;
IF OBJECT_ID('v_pedidos_repartidor',  'V') IS NOT NULL DROP VIEW v_pedidos_repartidor;
IF OBJECT_ID('v_pedidos_cliente',     'V') IS NOT NULL DROP VIEW v_pedidos_cliente;
IF OBJECT_ID('v_resumen_tiendas',     'V') IS NOT NULL DROP VIEW v_resumen_tiendas;
IF OBJECT_ID('v_catalogo_activo',     'V') IS NOT NULL DROP VIEW v_catalogo_activo;
IF OBJECT_ID('v_pedidos_completos',   'V') IS NOT NULL DROP VIEW v_pedidos_completos;

IF OBJECT_ID('tr_proteger_pedido_entregado', 'TR') IS NOT NULL DROP TRIGGER tr_proteger_pedido_entregado;
IF OBJECT_ID('tr_validar_estado',            'TR') IS NOT NULL DROP TRIGGER tr_validar_estado;

-- Las tablas se eliminan en orden inverso a sus FK para no romper dependencias
IF OBJECT_ID('pagos',           'U') IS NOT NULL DROP TABLE pagos;
IF OBJECT_ID('detalle_pedido',  'U') IS NOT NULL DROP TABLE detalle_pedido;
IF OBJECT_ID('pedidos',         'U') IS NOT NULL DROP TABLE pedidos;
IF OBJECT_ID('productos',       'U') IS NOT NULL DROP TABLE productos;
IF OBJECT_ID('zonas_entrega',   'U') IS NOT NULL DROP TABLE zonas_entrega;
IF OBJECT_ID('categorias',      'U') IS NOT NULL DROP TABLE categorias;
IF OBJECT_ID('establecimientos','U') IS NOT NULL DROP TABLE establecimientos;
IF OBJECT_ID('usuarios',        'U') IS NOT NULL DROP TABLE usuarios;
IF OBJECT_ID('roles',           'U') IS NOT NULL DROP TABLE roles;
GO

-- Roles del sistema: cliente, repartidor, administrador, admin_restaurante
CREATE TABLE roles (
    rol_id      INT           IDENTITY(1,1) PRIMARY KEY,
    nombre_rol  NVARCHAR(50)  NOT NULL,
    descripcion NVARCHAR(255) NULL
);
GO

CREATE TABLE usuarios (
    usuario_id         INT           IDENTITY(1,1) PRIMARY KEY,
    rol_id             INT           NOT NULL DEFAULT 1,
    establecimiento_id INT           NULL,        -- solo se usa si el rol es admin_restaurante
    cedula             NVARCHAR(10)  NULL,
    nombre             NVARCHAR(100) NOT NULL,
    apellido           NVARCHAR(100) NULL,
    email              NVARCHAR(150) NOT NULL,
    telefono           NVARCHAR(15)  NULL,
    contrasena_hash    NVARCHAR(255) NOT NULL,     -- nunca se guarda la contraseña en texto plano
    fecha_registro     DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_usuarios_email   UNIQUE (email),
    CONSTRAINT FK_usuarios_roles   FOREIGN KEY (rol_id) REFERENCES roles(rol_id)
);
GO

CREATE TABLE establecimientos (
    establecimiento_id     INT           IDENTITY(1,1) PRIMARY KEY,
    usuario_id             INT           NULL,     -- admin_restaurante encargado de este local
    nombre_establecimiento NVARCHAR(150) NOT NULL,
    descripcion            NVARCHAR(500) NULL,
    categoria               NVARCHAR(100) NULL,
    zona                    NVARCHAR(100) NULL,
    emoji                   NVARCHAR(10)  NULL DEFAULT N'🍽️',
    imagen_url              NVARCHAR(500) NULL,
    precio_min              DECIMAL(10,2) NOT NULL DEFAULT 0,
    precio_max              DECIMAL(10,2) NOT NULL DEFAULT 0,
    numero_cuenta           NVARCHAR(30)  NULL,     -- cuenta para pagos por transferencia
    activo                  BIT           NOT NULL DEFAULT 1,
    CONSTRAINT FK_establecimientos_usuarios FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id)
);
GO

CREATE TABLE categorias (
    categoria_id     INT           IDENTITY(1,1) PRIMARY KEY,
    nombre_categoria NVARCHAR(100) NOT NULL,
    descripcion      NVARCHAR(255) NULL
);
GO

CREATE TABLE productos (
    producto_id        INT           IDENTITY(1,1) PRIMARY KEY,
    establecimiento_id INT           NOT NULL,
    categoria_id       INT           NULL,
    nombre_producto    NVARCHAR(200) NOT NULL,
    descripcion        NVARCHAR(500) NULL,
    precio             DECIMAL(10,2) NOT NULL,
    disponible         BIT           NOT NULL DEFAULT 1,
    CONSTRAINT FK_productos_establecimientos FOREIGN KEY (establecimiento_id) REFERENCES establecimientos(establecimiento_id),
    CONSTRAINT FK_productos_categorias       FOREIGN KEY (categoria_id)       REFERENCES categorias(categoria_id)
);
GO

CREATE TABLE zonas_entrega (
    zona_id     INT           IDENTITY(1,1) PRIMARY KEY,
    nombre_zona NVARCHAR(100) NOT NULL,
    costo_envio DECIMAL(10,2) NOT NULL DEFAULT 0,
    activa      BIT           NOT NULL DEFAULT 1
);
GO

CREATE TABLE pedidos (
    pedido_id          INT           IDENTITY(1,1) PRIMARY KEY,
    comprador_id       INT           NOT NULL,
    entregador_id      INT           NULL,         -- se asigna cuando un repartidor toma el pedido
    establecimiento_id INT           NOT NULL,
    zona_id            INT           NULL,
    fecha_pedido       DATETIME2     NOT NULL DEFAULT GETDATE(),
    estado             NVARCHAR(50)  NOT NULL DEFAULT N'solicitado',
    direccion_detalle  NVARCHAR(255) NULL,
    total              DECIMAL(10,2) NOT NULL,
    notas              NVARCHAR(500) NULL,
    CONSTRAINT FK_pedidos_comprador       FOREIGN KEY (comprador_id)       REFERENCES usuarios(usuario_id),
    CONSTRAINT FK_pedidos_entregador      FOREIGN KEY (entregador_id)      REFERENCES usuarios(usuario_id),
    CONSTRAINT FK_pedidos_establecimiento FOREIGN KEY (establecimiento_id) REFERENCES establecimientos(establecimiento_id),
    CONSTRAINT FK_pedidos_zona            FOREIGN KEY (zona_id)            REFERENCES zonas_entrega(zona_id),
    -- el estado solo puede tomar uno de estos 4 valores; lo refuerza también un trigger
    CONSTRAINT CK_pedidos_estado          CHECK (estado IN (
        N'solicitado', N'en preparación', N'en camino', N'entregado'
    ))
);
GO

CREATE TABLE detalle_pedido (
    detalle_id      INT           IDENTITY(1,1) PRIMARY KEY,
    pedido_id       INT           NOT NULL,
    producto_id     INT           NULL,
    nombre          NVARCHAR(200) NOT NULL,        -- se guarda el nombre por si el producto cambia o se elimina después
    precio_unitario DECIMAL(10,2) NOT NULL,
    cantidad        INT           NOT NULL,
    subtotal        DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_detalle_pedido   FOREIGN KEY (pedido_id)   REFERENCES pedidos(pedido_id),
    CONSTRAINT FK_detalle_producto FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT CK_detalle_cantidad CHECK (cantidad > 0)
);
GO

CREATE TABLE pagos (
    pago_id     INT           IDENTITY(1,1) PRIMARY KEY,
    pedido_id   INT           NOT NULL,
    metodo_pago NVARCHAR(50)  NOT NULL,
    monto       DECIMAL(10,2) NOT NULL,
    estado_pago NVARCHAR(50)  NOT NULL DEFAULT N'completado',
    fecha_pago  DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_pagos_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(pedido_id),
    CONSTRAINT CK_pagos_metodo CHECK (metodo_pago IN (N'efectivo', N'transferencia'))
);
GO

-- Vista general con todos los datos de un pedido, usada en reportes y panel admin
CREATE VIEW v_pedidos_completos AS
    SELECT
        p.pedido_id                  AS id,
        p.estado,
        p.total,
        pa.metodo_pago,
        p.direccion_detalle          AS direccion_entrega,
        p.notas,
        p.fecha_pedido               AS fecha_creacion,
        u.nombre                     AS usuario_nombre,
        u.email                      AS usuario_email,
        e.nombre_establecimiento     AS tienda_nombre,
        e.emoji                      AS tienda_emoji,
        (SELECT COUNT(*) FROM detalle_pedido dp WHERE dp.pedido_id = p.pedido_id) AS num_items
    FROM pedidos p
    JOIN usuarios       u  ON p.comprador_id       = u.usuario_id
    JOIN establecimientos e ON p.establecimiento_id = e.establecimiento_id
    LEFT JOIN pagos     pa ON pa.pedido_id          = p.pedido_id;
GO

-- Catálogo de productos disponibles, usado para mostrar el menú en el frontend
CREATE VIEW v_catalogo_activo AS
    SELECT
        pr.producto_id               AS id,
        pr.nombre_producto           AS nombre,
        pr.descripcion,
        pr.precio,
        c.nombre_categoria           AS categoria,
        e.nombre_establecimiento     AS tienda_nombre,
        e.emoji                      AS tienda_emoji,
        e.zona                       AS tienda_zona
    FROM productos pr
    JOIN establecimientos e ON pr.establecimiento_id = e.establecimiento_id
    LEFT JOIN categorias  c ON pr.categoria_id       = c.categoria_id
    WHERE pr.disponible = 1 AND e.activo = 1;
GO

-- Las siguientes 3 vistas filtran lo que cada rol puede ver, sin exponer datos de otros usuarios
-- Vista del cliente: ve sus propios pedidos (el filtro por comprador_id se aplica en el backend)
CREATE VIEW v_pedidos_cliente AS
    SELECT
        p.pedido_id                  AS id,
        p.comprador_id,
        p.estado,
        p.total,
        pa.metodo_pago,
        p.direccion_detalle          AS direccion_entrega,
        p.notas,
        CONVERT(NVARCHAR(20), p.fecha_pedido, 120) AS fecha_creacion,
        e.nombre_establecimiento     AS tienda_nombre,
        e.emoji                      AS tienda_emoji
    FROM pedidos p
    JOIN establecimientos e ON p.establecimiento_id = e.establecimiento_id
    LEFT JOIN pagos pa      ON pa.pedido_id          = p.pedido_id;
GO

-- Vista del repartidor: solo pedidos todavía activos, no los ya entregados
CREATE VIEW v_pedidos_repartidor AS
    SELECT
        p.pedido_id                  AS id,
        p.entregador_id,
        p.estado,
        p.total,
        p.direccion_detalle          AS direccion_entrega,
        p.notas,
        CONVERT(NVARCHAR(20), p.fecha_pedido, 120) AS fecha_creacion,
        e.nombre_establecimiento     AS tienda_nombre,
        e.emoji                      AS tienda_emoji,
        e.zona                       AS tienda_zona,
        u.nombre                     AS cliente_nombre
    FROM pedidos p
    JOIN establecimientos e ON p.establecimiento_id = e.establecimiento_id
    JOIN usuarios u         ON p.comprador_id        = u.usuario_id
    WHERE p.estado IN (N'solicitado', N'en preparación', N'en camino');
GO

-- Vista del admin de restaurante: el backend filtra además por su propio establecimiento_id
CREATE VIEW v_pedidos_rest_admin AS
    SELECT
        p.pedido_id                  AS id,
        p.establecimiento_id,
        p.estado,
        p.total,
        p.direccion_detalle          AS direccion_entrega,
        p.notas,
        CONVERT(NVARCHAR(20), p.fecha_pedido, 120) AS fecha_creacion,
        u.nombre                     AS cliente_nombre,
        u.email                      AS cliente_email
    FROM pedidos p
    JOIN usuarios u ON p.comprador_id = u.usuario_id;
GO

-- Resumen por establecimiento: total de pedidos y productos activos, usado en el panel admin
CREATE VIEW v_resumen_tiendas AS
    SELECT
        e.establecimiento_id               AS id,
        e.nombre_establecimiento           AS nombre,
        e.categoria,
        e.zona,
        e.activo,
        COUNT(DISTINCT p.pedido_id)        AS total_pedidos,
        COUNT(DISTINCT pr.producto_id)     AS total_productos
    FROM establecimientos e
    LEFT JOIN pedidos   p  ON p.establecimiento_id  = e.establecimiento_id
    LEFT JOIN productos pr ON pr.establecimiento_id = e.establecimiento_id
                          AND pr.disponible = 1
    GROUP BY
        e.establecimiento_id,
        e.nombre_establecimiento,
        e.categoria,
        e.zona,
        e.activo;
GO
