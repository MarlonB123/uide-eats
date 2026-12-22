-- Stored procedures que encapsulan la lógica de negocio de los pedidos
-- sp_crear_pedido_completo:crea un pedido junto con su pago
-- sp_actualizar_estado_pedido:único punto autorizado para cambiar pedidos.estado
-- sp_tomar_pedido:asigna un repartidor a un pedido
-- sp_resumen_estadisticas:estadísticas generales de la plataforma

IF OBJECT_ID('sp_crear_pedido_completo', 'P') IS NOT NULL
    DROP PROCEDURE sp_crear_pedido_completo;
GO

-- Valida comprador, establecimiento y método de pago, luego inserta el pedido y su pago.
CREATE PROCEDURE sp_crear_pedido_completo
    @comprador_id       INT,
    @establecimiento_id INT,
    @zona_id            INT           = NULL,
    @metodo_pago        NVARCHAR(50),
    @direccion          NVARCHAR(255) = NULL,
    @total              DECIMAL(10,2),
    @notas              NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1 FROM usuarios
        WHERE usuario_id = @comprador_id AND rol_id = 1
    )
    BEGIN
        RAISERROR(N'El comprador no existe o no tiene rol de cliente.', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS (
        SELECT 1 FROM establecimientos
        WHERE establecimiento_id = @establecimiento_id AND activo = 1
    )
    BEGIN
        RAISERROR(N'El establecimiento no existe o no está activo.', 16, 1);
        RETURN;
    END;

    IF @metodo_pago NOT IN (N'efectivo', N'transferencia')
    BEGIN
        RAISERROR(N'Método de pago inválido. Use: efectivo o transferencia.', 16, 1);
        RETURN;
    END;

    INSERT INTO pedidos (
        comprador_id, establecimiento_id, zona_id,
        estado, total, direccion_detalle, notas
    )
    VALUES (
        @comprador_id, @establecimiento_id, @zona_id,
        N'solicitado', @total, @direccion, @notas
    );

    DECLARE @nuevo_pedido_id INT = SCOPE_IDENTITY();

    INSERT INTO pagos (pedido_id, metodo_pago, monto, estado_pago)
    VALUES (@nuevo_pedido_id, @metodo_pago, @total, N'completado');

    -- se devuelve el ID para que el backend pueda insertar el detalle del pedido después
    SELECT @nuevo_pedido_id AS pedido_id;
END;
GO

IF OBJECT_ID('sp_actualizar_estado_pedido', 'P') IS NOT NULL
    DROP PROCEDURE sp_actualizar_estado_pedido;
GO

-- Único punto del sistema autorizado para cambiar pedidos.estado.Ningún proceso externo puede tocar esa columna directamente
CREATE PROCEDURE sp_actualizar_estado_pedido
    @pedido_id    INT,
    @nuevo_estado NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF @nuevo_estado NOT IN (
        N'solicitado', N'en preparación', N'en camino', N'entregado'
    )
    BEGIN
        RAISERROR(N'Estado inválido. Opciones: solicitado, en preparación, en camino, entregado.', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM pedidos WHERE pedido_id = @pedido_id)
    BEGIN
        RAISERROR(N'Pedido no encontrado.', 16, 1);
        RETURN;
    END;

    IF EXISTS (
        SELECT 1 FROM pedidos
        WHERE pedido_id = @pedido_id AND estado = N'entregado'
    )
    BEGIN
        RAISERROR(N'No se puede modificar un pedido ya entregado.', 16, 1);
        RETURN;
    END;

    UPDATE pedidos SET estado = @nuevo_estado WHERE pedido_id = @pedido_id;

    SELECT estado FROM pedidos WHERE pedido_id = @pedido_id;
END;
GO

IF OBJECT_ID('sp_tomar_pedido', 'P') IS NOT NULL
    DROP PROCEDURE sp_tomar_pedido;
GO

-- Asigna un repartidor a un pedido en estado solicitado y evita que dos repartidores tomen el mismo pedido a la vez.
CREATE PROCEDURE sp_tomar_pedido
    @pedido_id     INT,
    @repartidor_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM pedidos WHERE pedido_id = @pedido_id)
    BEGIN
        RAISERROR(N'Pedido no encontrado.', 16, 1);
        RETURN;
    END;

    IF EXISTS (
        SELECT 1 FROM pedidos
        WHERE pedido_id = @pedido_id AND entregador_id IS NOT NULL
    )
    BEGIN
        RAISERROR(N'Este pedido ya fue tomado por otro repartidor.', 16, 1);
        RETURN;
    END;

    IF NOT EXISTS (
        SELECT 1 FROM pedidos
        WHERE pedido_id = @pedido_id AND estado = N'solicitado'
    )
    BEGIN
        RAISERROR(N'Solo se pueden tomar pedidos en estado solicitado.', 16, 1);
        RETURN;
    END;

    UPDATE pedidos
    SET entregador_id = @repartidor_id,
        estado        = N'en preparación'
    WHERE pedido_id = @pedido_id;

    SELECT pedido_id, estado, entregador_id
    FROM pedidos WHERE pedido_id = @pedido_id;
END;
GO

IF OBJECT_ID('sp_resumen_estadisticas', 'P') IS NOT NULL
    DROP PROCEDURE sp_resumen_estadisticas;
GO

-- Devuelve 4 result sets en una sola llamada: resumen global, pedidos por estado, top 5 restaurantes y métodos de pago más usados.
CREATE PROCEDURE sp_resumen_estadisticas
    @fecha_desde DATE = NULL,
    @fecha_hasta DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @fecha_desde IS NULL SET @fecha_desde = '2024-01-01';
    IF @fecha_hasta IS NULL SET @fecha_hasta = CAST(GETDATE() AS DATE);

    SELECT
        COUNT(*)    AS total_pedidos,
        SUM(total)  AS ingresos_totales,
        AVG(total)  AS ticket_promedio,
        MIN(total)  AS pedido_minimo,
        MAX(total)  AS pedido_maximo
    FROM pedidos
    WHERE CAST(fecha_pedido AS DATE) BETWEEN @fecha_desde AND @fecha_hasta;

    SELECT estado, COUNT(*) AS cantidad, SUM(total) AS ingresos
    FROM pedidos
    WHERE CAST(fecha_pedido AS DATE) BETWEEN @fecha_desde AND @fecha_hasta
    GROUP BY estado
    ORDER BY cantidad DESC;

    SELECT TOP 5
        e.nombre_establecimiento AS restaurante,
        COUNT(p.pedido_id)       AS pedidos,
        SUM(p.total)             AS ingresos
    FROM pedidos p
    JOIN establecimientos e ON p.establecimiento_id = e.establecimiento_id
    WHERE CAST(p.fecha_pedido AS DATE) BETWEEN @fecha_desde AND @fecha_hasta
    GROUP BY e.establecimiento_id, e.nombre_establecimiento
    ORDER BY ingresos DESC;

    SELECT pa.metodo_pago, COUNT(*) AS veces_usado, SUM(pa.monto) AS total_recaudado
    FROM pagos pa
    JOIN pedidos p ON pa.pedido_id = p.pedido_id
    WHERE CAST(p.fecha_pedido AS DATE) BETWEEN @fecha_desde AND @fecha_hasta
    GROUP BY pa.metodo_pago
    ORDER BY veces_usado DESC;
END;
GO
