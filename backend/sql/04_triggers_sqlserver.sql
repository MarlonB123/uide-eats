-- Triggers que protegen la integridad del estado de un pedido
-- Funcionan como última línea de defensa: aunque alguien actualice
-- la tabla directamente, estas reglas no se pueden saltar

IF OBJECT_ID('tr_validar_estado', 'TR') IS NOT NULL
    DROP TRIGGER tr_validar_estado;
GO

-- Si el nuevo estado no es uno de los 4 permitidos, revierte el cambio
CREATE TRIGGER tr_validar_estado
ON pedidos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted
        WHERE estado NOT IN (
            N'solicitado',
            N'en preparación',
            N'en camino',
            N'entregado'
        )
    )
    BEGIN
        RAISERROR(
            N'Estado inválido: debe ser solicitado, en preparación, en camino o entregado',
            16, 1
        );
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO

IF OBJECT_ID('tr_proteger_pedido_entregado', 'TR') IS NOT NULL
    DROP TRIGGER tr_proteger_pedido_entregado;
GO

-- Si el pedido ya estaba marcado como entregado, no se permite ningún cambio más
CREATE TRIGGER tr_proteger_pedido_entregado
ON pedidos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM deleted
        WHERE estado = N'entregado'
    )
    BEGIN
        RAISERROR(
            N'No se puede modificar el estado de un pedido que ya fue entregado.',
            16, 1
        );
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO
