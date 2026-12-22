-- Permisos de seguridad para el usuario de la aplicación
--
-- Idea principal: uide_eats_app puede leer casi todo, pero no puede
-- insertar, actualizar ni borrar directamente en pedidos ni pagos.
-- La única forma de modificar esas tablas es a través de los stored
-- procedures, que ya tienen las validaciones de negocio incluidas.
-- Así, aunque alguien conozca el nombre de la tabla, no puede
-- saltarse las reglas escribiendo un INSERT o UPDATE directo.

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'uide_eats_app')
BEGIN
    CREATE LOGIN uide_eats_app WITH PASSWORD = N'CAMBIAR_ESTA_CLAVE_1!';
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'uide_eats_app')
BEGIN
    CREATE USER uide_eats_app FOR LOGIN uide_eats_app;
END;
GO

-- Lectura en las vistas filtradas por rol
GRANT SELECT ON v_pedidos_completos   TO uide_eats_app;
GRANT SELECT ON v_catalogo_activo     TO uide_eats_app;
GRANT SELECT ON v_resumen_tiendas     TO uide_eats_app;
GRANT SELECT ON v_pedidos_cliente     TO uide_eats_app;
GRANT SELECT ON v_pedidos_repartidor  TO uide_eats_app;
GRANT SELECT ON v_pedidos_rest_admin  TO uide_eats_app;
GO

-- Lectura en tablas de catálogo
GRANT SELECT ON usuarios          TO uide_eats_app;
GRANT SELECT ON establecimientos  TO uide_eats_app;
GRANT SELECT ON productos         TO uide_eats_app;
GRANT SELECT ON categorias        TO uide_eats_app;
GRANT SELECT ON zonas_entrega     TO uide_eats_app;
GRANT SELECT ON roles             TO uide_eats_app;
GO

-- Estas tablas no son sensibles, la app puede escribir en ellas directamente
GRANT INSERT, UPDATE ON usuarios         TO uide_eats_app;
GRANT INSERT, UPDATE ON establecimientos TO uide_eats_app;
GRANT INSERT, UPDATE ON productos        TO uide_eats_app;
GRANT INSERT         ON categorias       TO uide_eats_app;

-- detalle_pedido se puede crear pero no editar ni borrar después de creado
GRANT SELECT, INSERT ON detalle_pedido TO uide_eats_app;
DENY  UPDATE, DELETE ON detalle_pedido TO uide_eats_app;
GO

-- pedidos y pagos: solo lectura directa. Toda escritura pasa por los SPs.
GRANT SELECT ON pedidos TO uide_eats_app;
GRANT SELECT ON pagos   TO uide_eats_app;
DENY  INSERT, UPDATE, DELETE ON pedidos TO uide_eats_app;
DENY  INSERT, UPDATE, DELETE ON pagos   TO uide_eats_app;
GO

-- Los stored procedures sí pueden escribir en pedidos y pagos por dentro,
-- así que solo necesitamos darle permiso de ejecución a la app
GRANT EXECUTE ON sp_crear_pedido_completo    TO uide_eats_app;
GRANT EXECUTE ON sp_actualizar_estado_pedido TO uide_eats_app;
GRANT EXECUTE ON sp_tomar_pedido             TO uide_eats_app;
GRANT EXECUTE ON sp_resumen_estadisticas     TO uide_eats_app;
GO

-- Usuario aparte para correr migraciones y scripts de mantenimiento.
-- Nunca se usa desde la aplicación, solo de forma manual.
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'uide_eats_admin')
BEGIN
    CREATE LOGIN uide_eats_admin WITH PASSWORD = N'CAMBIAR_ESTA_CLAVE_1!';
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'uide_eats_admin')
BEGIN
    CREATE USER uide_eats_admin FOR LOGIN uide_eats_admin;
    ALTER ROLE db_owner ADD MEMBER uide_eats_admin;
END;
GO

-- Consulta para revisar todos los permisos asignados a uide_eats_app
SELECT
    dp.name        AS usuario,
    o.name         AS objeto,
    p.permission_name,
    p.state_desc   AS accion
FROM sys.database_permissions p
JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
JOIN sys.objects             o  ON p.major_id             = o.object_id
WHERE dp.name = N'uide_eats_app'
ORDER BY o.name, p.permission_name;
GO
