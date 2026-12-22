SELECT * FROM sys.tables;
SELECT * FROM sys.views;
SELECT name FROM sys.procedures;
SELECT name FROM sys.triggers;


SELECT * FROM usuarios;
SELECT * FROM establecimientos WHERE activo = 1;
SELECT nombre_producto, precio FROM productos WHERE establecimiento_id = 1;


SELECT * FROM v_pedidos_completos;
SELECT * FROM v_resumen_tiendas;

EXEC sp_resumen_estadisticas;  


SELECT TOP 1 pedido_id, estado FROM pedidos WHERE estado = 'entregado';  
 

UPDATE pedidos SET estado = 'en camino' WHERE pedido_id = 1;   --pedido entregado inamomible