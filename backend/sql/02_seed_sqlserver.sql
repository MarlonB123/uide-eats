-- Usuarios ficticios. La clave de todas las cuentas de prueba es: Demo2026
-- DML de UIDE Eats: datos de prueba para todas las tablas
-- Se usa SET IDENTITY_INSERT porque insertamos IDs fijos para mantener
-- las relaciones entre pedidos, productos y usuarios consistentes

SET IDENTITY_INSERT roles ON;
INSERT INTO roles (rol_id, nombre_rol, descripcion) VALUES
    (1, N'cliente',           N'Usuario que realiza pedidos en la plataforma'),
    (2, N'repartidor',        N'Estudiante que entrega pedidos en horas libres'),
    (3, N'administrador',     N'Gestiona todos los establecimientos, productos y pedidos'),
    (4, N'admin_restaurante', N'Gestiona su propio restaurante y productos');
SET IDENTITY_INSERT roles OFF;
GO

SET IDENTITY_INSERT categorias ON;
INSERT INTO categorias (categoria_id, nombre_categoria, descripcion) VALUES
    (1,  N'Hamburguesas',   N'Hamburguesas artesanales y combos'),
    (2,  N'Pizza',          N'Pizzas personales y medianas'),
    (3,  N'Arepas',         N'Arepas rellenas y tostadas'),
    (4,  N'Bebidas',        N'Gaseosas, jugos naturales, agua y café'),
    (5,  N'Desayunos',      N'Desayunos completos y tradicionales'),
    (6,  N'Gordos',         N'Panes rellenos tipo gordo'),
    (7,  N'Almuerzos',      N'Almuerzos completos del día'),
    (8,  N'Bocaditos',      N'Snacks, empanadas y entradas'),
    (9,  N'Postres',        N'Postres y dulces artesanales'),
    (10, N'Tradicionales',  N'Comida tradicional ecuatoriana'),
    (11, N'Adicionales',    N'Extras y complementos del pedido'),
    (12, N'Bollos',         N'Bollos estilo campus'),
    (13, N'Ensaladas',      N'Ensaladas frescas y saludables'),
    (14, N'Sánduches',      N'Sánduches y wraps calientes'),
    (15, N'Sopas',          N'Sopas y caldos tradicionales'),
    (16, N'Batidos',        N'Batidos y smoothies naturales'),
    (17, N'Combos',         N'Combos especiales con descuento'),
    (18, N'Vegano',         N'Opciones vegetarianas y veganas'),
    (19, N'Mariscos',       N'Ceviches y mariscos frescos'),
    (20, N'Panadería',      N'Pan artesanal y pastelería');
SET IDENTITY_INSERT categorias OFF;
GO

SET IDENTITY_INSERT zonas_entrega ON;
INSERT INTO zonas_entrega (zona_id, nombre_zona, costo_envio, activa) VALUES
    (1,  N'Zona Food Trucks',      0.00, 1),
    (2,  N'Hanaska',               0.00, 1),
    (3,  N'El College',            0.00, 1),
    (4,  N'Campus UIDE',           0.00, 1),
    (5,  N'Automotriz',            0.00, 1),
    (6,  N'Ingeniería',            0.00, 1),
    (7,  N'Gastronomía',           0.00, 1),
    (8,  N'Coliseo',               0.00, 1),
    (9,  N'Biblioteca Central',    0.00, 1),
    (10, N'Canchas Deportivas',    0.00, 1),
    (11, N'Área de Investigación', 0.00, 1),
    (12, N'Posgrado',              0.00, 1),
    (13, N'Parqueadero Norte',     0.00, 1),
    (14, N'Parqueadero Sur',       0.00, 1),
    (15, N'Auditorio UIDE',        0.00, 1),
    (16, N'Lab. Computación',      0.00, 1),
    (17, N'Visera',                0.00, 1),
    (18, N'Edificio Medicina',     0.00, 1),
    (19, N'Recepción Principal',   0.00, 1),
    (20, N'Sala de Profesores',    0.00, 1);
SET IDENTITY_INSERT zonas_entrega OFF;
GO

-- Todas las contraseñas de prueba son "123456", excepto admin@uide-eats.test que usa "admin2026". Los hashes están generados con bcrypt
SET IDENTITY_INSERT usuarios ON;
INSERT INTO usuarios
    (usuario_id, rol_id, establecimiento_id, cedula, nombre, apellido, email, telefono, contrasena_hash, fecha_registro)
VALUES
-- clientes
(1,  1, NULL, NULL, N'Juan',     N'Pérez',    N'juan@uide-eats.test',          N'0991234567', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-10 08:00:00'),
(2,  1, NULL, NULL, N'María',    N'García',   N'maria@uide-eats.test',         N'0997654321', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-11 09:15:00'),
(3,  1, NULL, NULL, N'Sofía',    N'Mendoza',  N'sofia@uide-eats.test',         N'0993333444', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-12 10:30:00'),
(4,  1, NULL, NULL, N'Diego',    N'Torres',   N'diego@uide-eats.test',         N'0994444555', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-13 11:00:00'),
(5,  1, NULL, NULL, N'Valentina',N'Vásquez',  N'valentina@uide-eats.test',     N'0995555666', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-14 12:00:00'),
(6,  1, NULL, NULL, N'Andrés',   N'Salinas',  N'andres@uide-eats.test',        N'0996666777', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-15 13:00:00'),
(7,  1, NULL, NULL, N'Camila',   N'Ortega',   N'camila@uide-eats.test',        N'0997777888', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-16 14:00:00'),
(8,  1, NULL, NULL, N'Sebastián',N'Mora',     N'sebastian@uide-eats.test',     N'0998888999', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-17 15:00:00'),
(9,  1, NULL, NULL, N'Isabella', N'Castro',   N'isabella@uide-eats.test',      N'0999990001', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-18 08:30:00'),
(10, 1, NULL, NULL, N'Mateo',    N'Espinoza', N'mateo@uide-eats.test',         N'0999990002', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-19 09:30:00'),
(11, 1, NULL, NULL, N'Lucía',    N'Jiménez',  N'lucia@uide-eats.test',         N'0999990003', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-20 10:00:00'),
(12, 1, NULL, NULL, N'Felipe',   N'Herrera',  N'felipe@uide-eats.test',        N'0999990004', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-21 11:30:00'),
(13, 1, NULL, NULL, N'Daniela',  N'Rosero',   N'daniela@uide-eats.test',       N'0999990005', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-22 12:30:00'),
(14, 1, NULL, NULL, N'Nicolás',  N'Pinto',    N'nicolas@uide-eats.test',       N'0999990006', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-23 13:30:00'),
-- repartidores
(15, 2, NULL, N'0000000001', N'Carlos',   N'Ramos',    N'carlos.entregador@uide-eats.test', N'0992222333', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-10 08:00:00'),
(16, 2, NULL, N'0000000002', N'Paola',    N'Suárez',   N'paola.entregador@uide-eats.test',  N'0993333001', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-11 09:00:00'),
-- administrador global
(17, 3, NULL, NULL, N'Admin',    N'UIDE',     N'admin@uide-eats.test',          N'0990000001', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-01-01 00:00:00'),
-- admins de restaurante (el establecimiento_id se completa más abajo con UPDATE)
(18, 4, NULL, NULL, N'Admin Cargo',        NULL, N'cargo@uide-eats.test',        N'0990000010', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.',   '2026-01-01 00:00:00'),
(19, 4, NULL, NULL, N'Admin Hanaska',      NULL, N'hanaska@uide-eats.test',      N'0990000011', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.',   '2026-01-01 00:00:00'),
(20, 4, NULL, NULL, N'Admin El College',   NULL, N'college@uide-eats.test',      N'0990000012', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.',   '2026-01-01 00:00:00'),
(21, 4, NULL, NULL, N'Admin Piedra Negra', NULL, N'piedranegra@uide-eats.test',  N'0990000013', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.',   '2026-01-01 00:00:00'),
(22, 4, NULL, NULL, N'Admin El Capi',      NULL, N'capi@uide-eats.test',         N'0990000014', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.',   '2026-01-01 00:00:00'),
-- clientes adicionales
(23, 1, NULL, NULL, N'Gabriela', N'Chávez',   N'gabriela@uide-eats.test',      N'0999990007', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-02-01 08:00:00'),
(24, 1, NULL, NULL, N'Javier',   N'Alvarado', N'javier@uide-eats.test',        N'0999990008', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-02-05 09:00:00'),
(25, 1, NULL, NULL, N'Mariana',  N'Flores',   N'mariana@uide-eats.test',       N'0999990009', N'$2b$12$BdPVC96R4c5/dPMA3ngITeG7uVaFqP4u7mv5/0CvRZa.t/EAnOFh.', '2026-02-10 10:00:00');
SET IDENTITY_INSERT usuarios OFF;
GO

SET IDENTITY_INSERT establecimientos ON;
INSERT INTO establecimientos
    (establecimiento_id, usuario_id, nombre_establecimiento, descripcion, categoria, zona, emoji, imagen_url, precio_min, precio_max, activo)
VALUES
(1,  18, N'Cargo',        N'Hamburguesas, pizzas, arepas y papas fritas',    N'Comida Rápida',           N'Zona Food Trucks', N'🍔', N'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&auto=format', 1.00, 6.00, 1),
(2,  19, N'Hanaska',      N'Desayunos, gordos y almuerzos completos',         N'Cafetería',               N'Edificio Aulas, Subsuelo 2', N'🍳', N'https://images.unsplash.com/photo-1484723091739-30ad0248ae3a?w=400&auto=format', 2.00, 5.00, 1),
(3,  20, N'El College',   N'Almuerzos, desayunos y bocaditos',                N'Cafetería Completa',      N'Frente a Biblioteca', N'🍱', N'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400&auto=format', 0.50, 6.00, 1),
(4,  21, N'Piedra Negra', N'Humitas, tamales y tés tradicionales',            N'Desayunos Tradicionales', N'Edificio Aulas, Planta Baja', N'🫖', N'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400&auto=format', 1.50, 4.00, 1),
(5,  22, N'El Capi',      N'Bollos y hamburguesas artesanales',               N'Comida Rápida',           N'Automotriz',  N'🥙', N'https://images.unsplash.com/photo-1481931098730-318b6f776db0?w=400&auto=format', 2.50, 4.00, 1),
-- locales de prueba, inactivos, solo para mostrar el filtro activo=0
(6,  NULL, N'La Esquina del Sabor', N'Ceviches y mariscos. Prueba de concepto.',   N'Mariscos',    N'Campus UIDE', N'🦐', NULL, 3.00, 8.00, 0),
(7,  NULL, N'Green Bowl',           N'Ensaladas saludables y wraps veganos.',       N'Vegano',      N'Ingeniería',  N'🥗', NULL, 2.00, 6.00, 0),
(8,  NULL, N'El Horno',             N'Panadería y pastelería artesanal.',           N'Panadería',   N'Biblioteca',  N'🥐', NULL, 0.50, 5.00, 0),
(9,  NULL, N'Sazón Casero',         N'Sopas, seco y menestras caseras.',            N'Almuerzos',   N'Gastronomía', N'🍲', NULL, 2.00, 5.00, 0),
(10, NULL, N'Batidos Express',      N'Batidos naturales y jugos fríos.',            N'Bebidas',     N'Canchas',     N'🥤', NULL, 1.50, 4.00, 0);
SET IDENTITY_INSERT establecimientos OFF;
GO

-- Ahora que existen los establecimientos, vinculamos a cada admin con su local
UPDATE usuarios SET establecimiento_id = 1 WHERE usuario_id = 18;
UPDATE usuarios SET establecimiento_id = 2 WHERE usuario_id = 19;
UPDATE usuarios SET establecimiento_id = 3 WHERE usuario_id = 20;
UPDATE usuarios SET establecimiento_id = 4 WHERE usuario_id = 21;
UPDATE usuarios SET establecimiento_id = 5 WHERE usuario_id = 22;
GO

SET IDENTITY_INSERT productos ON;
INSERT INTO productos
    (producto_id, establecimiento_id, categoria_id, nombre_producto, descripcion, precio, disponible)
VALUES
-- Cargo
(1,  1, 1,  N'Hamburguesa Clásica',   N'Carne, lechuga, tomate, cebolla y salsas',        2.50, 1),
(2,  1, 1,  N'Hamburguesa Doble',     N'Doble carne, queso y salsa especial de la casa',  4.00, 1),
(3,  1, 1,  N'Hamburguesa de Pollo',  N'Pechuga apanada, lechuga, tomate y mayonesa',     3.00, 1),
(4,  1, 1,  N'Combo Burger + Papas',  N'Hamburguesa clásica con porción de papas fritas', 4.50, 1),
(5,  1, 2,  N'Pizza Personal',        N'Salsa de tomate, mozzarella y toppings a elegir', 3.00, 1),
(6,  1, 2,  N'Pizza Mediana',         N'Pepperoni, jamón y queso. 6 porciones',           5.00, 1),
(7,  1, 3,  N'Arepa con Queso',       N'Arepa rellena de queso fundido',                  2.00, 1),
(8,  1, 4,  N'Gaseosa 12oz',          N'Coca-Cola, Sprite o Fanta. Con hielo',            1.00, 1),
(9,  1, 4,  N'Agua 500ml',            N'Agua mineral bien fría',                          0.75, 1),
-- Hanaska
(10, 2, 5,  N'Desayuno Clásico',      N'Huevos revueltos, pan y jugo natural',            2.00, 1),
(11, 2, 5,  N'Desayuno Completo',     N'Huevos, arroz, café y jugo',                      3.00, 1),
(12, 2, 5,  N'Bolón con Huevo',       N'Bolón de verde con huevo frito y café',           2.50, 1),
(13, 2, 5,  N'Tostadas con Queso',    N'Pan tostado con queso y mermelada, con café',     2.00, 1),
(14, 2, 6,  N'Gordo Clásico',         N'Pan grande relleno de pollo, queso y vegetales',  3.50, 1),
(15, 2, 6,  N'Gordo de Carne',        N'Pan grande con carne, cebolla y ají',             3.50, 1),
(16, 2, 7,  N'Almuerzo Completo',     N'Arroz + segundo + jugo. Menú del día',            4.00, 1),
(17, 2, 4,  N'Jugo Natural',          N'Naranja, mora o maracuyá. Fresco del día',        1.00, 1),
(18, 2, 4,  N'Café',                  N'Café negro o con leche',                          0.75, 1),
-- El College
(19, 3, 7,  N'Almuerzo Completo',     N'Jugo + sopa + segundo. Mejor precio de la UIDE',  2.85, 1),
(20, 3, 7,  N'Almuerzo Especial',     N'Jugo + sopa + segundo + postre. Menú del día',    4.50, 1),
(21, 3, 5,  N'Desayuno Básico',       N'Café o jugo + pan con queso o mermelada',         1.35, 1),
(22, 3, 5,  N'Bolón de Verde',        N'Bolón relleno de queso o chicharrón con café',    2.00, 1),
(23, 3, 8,  N'Empanada de Viento',    N'Empanada frita de queso con azúcar',              0.75, 1),
(24, 3, 8,  N'Papa Rellena',          N'Papa rellena de carne o atún, frita',             1.50, 1),
(25, 3, 9,  N'Tres Leches',           N'Bizcocho bañado en tres tipos de leche',          1.50, 1),
(26, 3, 4,  N'Jugo del Día',          N'Jugo natural según la fruta del día',             0.75, 1),
(27, 3, 4,  N'Café',                  N'Café negro o con leche',                          0.75, 1),
-- Piedra Negra
(28, 4, 10, N'Humitas',               N'Masa de choclo en hoja, saladas o dulces',        2.50, 1),
(29, 4, 10, N'Humitas + Café',        N'Humitas con café negro o con leche',              3.50, 1),
(30, 4, 10, N'Tamales',               N'Masa de maíz rellena de pollo o cerdo',           2.50, 1),
(31, 4, 10, N'Tamal + Té',            N'Tamal con infusión a elegir',                     3.50, 1),
(32, 4, 10, N'Quimbolito',            N'Pastel de maíz dulce en hoja de achira',          1.50, 1),
(33, 4, 10, N'Empanada de Morocho',   N'Empanada de morocho rellena de carne, horneada',  1.50, 1),
(34, 4, 10, N'Pan de Yema',           N'Pan artesanal suave con yema de huevo',           1.00, 1),
(35, 4, 4,  N'Expreso',               N'Shot de café concentrado',                        1.50, 1),
(36, 4, 4,  N'Café con Leche',        N'Expreso con leche caliente',                      2.00, 1),
(37, 4, 4,  N'Té de Manzanilla',      N'Infusión relajante y digestiva',                  1.50, 1),
(38, 4, 20, N'Galleta Artesanal',     N'Galleta de avena con chips de chocolate',         0.75, 1),
-- El Capi
(39, 5, 12, N'Bollo Clásico',         N'Bollo de hamburguesa con carne, lechuga y salsas', 2.50, 1),
(40, 5, 12, N'Bollo con Queso',       N'Con queso fundido y salsas de la casa',            3.00, 1),
(41, 5, 12, N'Bollo Doble',           N'Doble carne, queso, cebolla y salsas especiales',  3.50, 1),
(42, 5, 12, N'Bollo Especial El Capi',N'Grande con bacon, queso, huevo y salsas',          4.00, 1),
(43, 5, 1,  N'Hamburguesa Sencilla',  N'Carne, lechuga, tomate y salsas. Sin extras',      3.00, 1),
(44, 5, 8,  N'Hot Dog',               N'Salchicha en pan con mostaza, mayonesa y ketchup', 2.00, 1),
(45, 5, 11, N'Papas Fritas',          N'Porción de papas fritas crocantes con sal',        1.50, 1),
(46, 5, 4,  N'Gaseosa',               N'Coca-Cola, Sprite o Fanta bien fría',              1.00, 1),
(47, 5, 4,  N'Agua 500ml',            N'Agua mineral sin gas',                             0.50, 1),
-- productos extra en Cargo y otros locales, para superar los 50 productos
(48, 1, 17, N'Combo Doble + Papas',   N'Hamburguesa doble con porción extra de papas',     5.50, 1),
(49, 2, 16, N'Batido de Mora',        N'Batido natural de mora con leche',                 2.00, 1),
(50, 3, 9,  N'Brownie de Chocolate',  N'Brownie húmedo con nueces y chocolate',            1.75, 1),
(51, 4, 10, N'Queso de Hoja',         N'Queso fresco ecuatoriano en rodajas',              1.50, 1),
(52, 5, 11, N'Salsa Extra',           N'Porción extra de salsa de la casa',                0.50, 1);
SET IDENTITY_INSERT productos OFF;
GO

-- Pedidos de prueba con distintos estados y fechas, para tener historial real que mostrar
SET IDENTITY_INSERT pedidos ON;
INSERT INTO pedidos
    (pedido_id, comprador_id, entregador_id, establecimiento_id, zona_id, fecha_pedido, estado, direccion_detalle, total)
VALUES
(1,  1, 15, 3, 3,  '2026-01-20 12:15:00', N'entregado',       N'Campus UIDE',   2.85),
(2,  1, 15, 1, 1,  '2026-01-21 13:00:00', N'entregado',       N'Campus UIDE',   6.00),
(3,  1, NULL,2, 2,  '2026-01-22 08:30:00', N'en preparación', N'Ingeniería – Piso 1',    7.50),
(4,  2, 15, 4, 4,  '2026-01-23 09:00:00', N'entregado',       N'Campus UIDE',   5.00),
(5,  2, 15, 5, 5,  '2026-01-24 14:00:00', N'en camino',       N'Automotriz',6.50),
(6,  3, NULL,3, 3,  '2026-01-25 12:00:00', N'solicitado',     N'Edificio B',    6.00),
(7,  4, 15, 1, 1,  '2026-01-26 13:30:00', N'entregado',       N'Coliseo',       9.50),
(8,  1, 15, 4, 4,  '2026-01-27 09:15:00', N'entregado',       N'Campus UIDE',   4.50),
(9,  2, 15, 1, 1,  '2026-01-28 13:00:00', N'entregado',       N'Campus UIDE',   4.75),
(10, 4, NULL,2, 2,  '2026-01-29 08:00:00', N'solicitado',     N'Biblioteca',    5.50),
(11, 5, 16, 1, 1,  '2026-02-03 12:30:00', N'entregado',       N'Ingeniería – Piso 2', 7.00),
(12, 6, 16, 2, 2,  '2026-02-05 08:45:00', N'entregado',       N'Gastronomía',        5.50),
(13, 7, 15, 3, 3,  '2026-02-08 12:00:00', N'entregado',       N'Campus UIDE',   4.35),
(14, 8, NULL,4, 4,  '2026-02-10 09:30:00', N'entregado',      N'Canchas',       6.50),
(15, 9, 16, 5, 5,  '2026-02-12 14:15:00', N'entregado',       N'Automotriz',5.50),
(16, 10, 15, 1, 6, '2026-03-01 13:00:00', N'entregado',       N'Ingeniería – Piso 3', 8.50),
(17, 11, 16, 2, 7, '2026-03-05 08:30:00', N'entregado',       N'Gastronomía',        6.00),
(18, 12, 15, 3, 3, '2026-03-10 12:30:00', N'entregado',       N'Campus UIDE',   3.60),
(19, 13, NULL,4, 4, '2026-03-15 09:00:00', N'entregado',      N'Campus UIDE',   5.00),
(20, 14, 16, 5, 5, '2026-03-20 14:30:00', N'entregado',       N'Automotriz',6.00),
(21, 1, 15, 1, 8,  '2026-04-02 13:00:00', N'entregado',       N'Coliseo',       5.50),
(22, 2, NULL,3, 9,  '2026-04-15 12:15:00', N'entregado',      N'Biblioteca',    4.35),
(23, 23,16, 2, 2,  '2026-05-03 08:45:00', N'entregado',       N'Hanaska',       7.50),
(24, 24,NULL,5, 5,  '2026-05-20 14:00:00', N'en preparación', N'Automotriz',4.00),
(25, 25,15, 4, 4,  '2026-06-10 09:30:00', N'solicitado',      N'Campus UIDE',   5.00);
SET IDENTITY_INSERT pedidos OFF;
GO

SET IDENTITY_INSERT detalle_pedido ON;
INSERT INTO detalle_pedido
    (detalle_id, pedido_id, producto_id, nombre, precio_unitario, cantidad, subtotal)
VALUES
(1,  1,  19, N'Almuerzo Completo',     2.85, 1, 2.85),
(2,  2,  2,  N'Hamburguesa Doble',     4.00, 1, 4.00),
(3,  2,  7,  N'Arepa con Queso',       2.00, 1, 2.00),
(4,  3,  14, N'Gordo Clásico',         3.50, 1, 3.50),
(5,  3,  10, N'Desayuno Clásico',      2.00, 1, 2.00),
(6,  3,  13, N'Tostadas con Queso',    2.00, 1, 2.00),
(7,  4,  29, N'Humitas + Café',        3.50, 1, 3.50),
(8,  4,  37, N'Té de Manzanilla',      1.50, 1, 1.50),
(9,  5,  42, N'Bollo Especial El Capi',4.00, 1, 4.00),
(10, 5,  46, N'Gaseosa',               1.00, 1, 1.00),
(11, 5,  45, N'Papas Fritas',          1.50, 1, 1.50),
(12, 6,  20, N'Almuerzo Especial',     4.50, 1, 4.50),
(13, 6,  23, N'Empanada de Viento',    0.75, 1, 0.75),
(14, 6,  26, N'Jugo del Día',          0.75, 1, 0.75),
(15, 7,  4,  N'Combo Burger + Papas',  4.50, 1, 4.50),
(16, 7,  6,  N'Pizza Mediana',         5.00, 1, 5.00),
(17, 8,  30, N'Tamales',               2.50, 1, 2.50),
(18, 8,  36, N'Café con Leche',        2.00, 1, 2.00),
(19, 9,  3,  N'Hamburguesa de Pollo',  3.00, 1, 3.00),
(20, 9,  8,  N'Gaseosa 12oz',          1.00, 1, 1.00),
(21, 9,  9,  N'Agua 500ml',            0.75, 1, 0.75),
(22, 10, 11, N'Desayuno Completo',     3.00, 1, 3.00),
(23, 10, 12, N'Bolón con Huevo',       2.50, 1, 2.50),
(24, 11, 48, N'Combo Doble + Papas',   5.50, 1, 5.50),
(25, 11, 8,  N'Gaseosa 12oz',          1.00, 2, 2.00),
(26, 12, 15, N'Gordo de Carne',        3.50, 1, 3.50),
(27, 12, 17, N'Jugo Natural',          1.00, 1, 1.00),
(28, 12, 18, N'Café',                  0.75, 1, 0.75),
(29, 13, 19, N'Almuerzo Completo',     2.85, 1, 2.85),
(30, 13, 27, N'Café',                  0.75, 2, 1.50),
(31, 14, 31, N'Tamal + Té',            3.50, 1, 3.50),
(32, 14, 32, N'Quimbolito',            1.50, 2, 3.00),
(33, 15, 41, N'Bollo Doble',           3.50, 1, 3.50),
(34, 15, 47, N'Agua 500ml',            0.50, 2, 1.00),
(35, 15, 44, N'Hot Dog',               2.00, 1, 2.00),
(36, 16, 6,  N'Pizza Mediana',         5.00, 1, 5.00),
(37, 16, 8,  N'Gaseosa 12oz',          1.00, 2, 2.00),
(38, 16, 7,  N'Arepa con Queso',       2.00, 1, 2.00),
(39, 17, 16, N'Almuerzo Completo',     4.00, 1, 4.00),
(40, 17, 49, N'Batido de Mora',        2.00, 1, 2.00),
(41, 18, 19, N'Almuerzo Completo',     2.85, 1, 2.85),
(42, 18, 27, N'Café',                  0.75, 1, 0.75),
(43, 19, 28, N'Humitas',               2.50, 1, 2.50),
(44, 19, 35, N'Expreso',               1.50, 1, 1.50),
(45, 19, 38, N'Galleta Artesanal',     0.75, 1, 0.75),
(46, 20, 39, N'Bollo Clásico',         2.50, 1, 2.50),
(47, 20, 45, N'Papas Fritas',          1.50, 1, 1.50),
(48, 20, 46, N'Gaseosa',               1.00, 1, 1.00),
(49, 20, 52, N'Salsa Extra',           0.50, 2, 1.00),
(50, 21, 5,  N'Pizza Personal',        3.00, 1, 3.00),
(51, 21, 7,  N'Arepa con Queso',       2.00, 1, 2.00),
(52, 21, 9,  N'Agua 500ml',            0.75, 1, 0.75),
(53, 22, 19, N'Almuerzo Completo',     2.85, 1, 2.85),
(54, 22, 25, N'Tres Leches',           1.50, 1, 1.50),
(55, 23, 14, N'Gordo Clásico',         3.50, 1, 3.50),
(56, 23, 49, N'Batido de Mora',        2.00, 1, 2.00),
(57, 23, 16, N'Almuerzo Completo',     4.00, 1, 4.00),
(58, 24, 42, N'Bollo Especial El Capi',4.00, 1, 4.00),
(59, 25, 28, N'Humitas',               2.50, 1, 2.50),
(60, 25, 51, N'Queso de Hoja',         1.50, 1, 1.50),
(61, 25, 37, N'Té de Manzanilla',      1.50, 1, 1.50);
SET IDENTITY_INSERT detalle_pedido OFF;
GO

SET IDENTITY_INSERT pagos ON;
INSERT INTO pagos (pago_id, pedido_id, metodo_pago, monto, estado_pago, fecha_pago) VALUES
(1,  1,  N'efectivo',     2.85, N'completado', '2026-01-20 12:20:00'),
(2,  2,  N'efectivo',     6.00, N'completado', '2026-01-21 13:05:00'),
(3,  3,  N'efectivo',     7.50, N'completado', '2026-01-22 08:35:00'),
(4,  4,  N'efectivo',     5.00, N'completado', '2026-01-23 09:05:00'),
(5,  5,  N'efectivo',     6.50, N'completado', '2026-01-24 14:05:00'),
(6,  6,  N'efectivo',     6.00, N'completado', '2026-01-25 12:05:00'),
(7,  7,  N'efectivo',     9.50, N'completado', '2026-01-26 13:35:00'),
(8,  8,  N'efectivo',     4.50, N'completado', '2026-01-27 09:20:00'),
(9,  9,  N'transferencia', 4.75, N'completado', '2026-01-28 13:05:00'),
(10, 10, N'efectivo',     5.50, N'completado', '2026-01-29 08:05:00'),
(11, 11, N'transferencia',7.00, N'completado', '2026-02-03 12:35:00'),
(12, 12, N'efectivo',     5.50, N'completado', '2026-02-05 08:50:00'),
(13, 13, N'efectivo',     4.35, N'completado', '2026-02-08 12:05:00'),
(14, 14, N'transferencia',6.50, N'completado', '2026-02-10 09:35:00'),
(15, 15, N'efectivo',     5.50, N'completado', '2026-02-12 14:20:00'),
(16, 16, N'transferencia',8.50, N'completado', '2026-03-01 13:05:00'),
(17, 17, N'efectivo',     6.00, N'completado', '2026-03-05 08:35:00'),
(18, 18, N'efectivo',     3.60, N'completado', '2026-03-10 12:35:00'),
(19, 19, N'efectivo',     5.00, N'completado', '2026-03-15 09:05:00'),
(20, 20, N'transferencia',6.00, N'completado', '2026-03-20 14:35:00'),
(21, 21, N'efectivo',     5.50, N'completado', '2026-04-02 13:05:00'),
(22, 22, N'transferencia',4.35, N'completado', '2026-04-15 12:20:00'),
(23, 23, N'efectivo',     7.50, N'completado', '2026-05-03 08:50:00'),
(24, 24, N'efectivo',     4.00, N'completado', '2026-05-20 14:05:00'),
(25, 25, N'transferencia',5.00, N'completado', '2026-06-10 09:35:00');
SET IDENTITY_INSERT pagos OFF;
GO

PRINT N'Seed data cargado: 4 roles, 20 categorias, 20 zonas, 25 usuarios, 10 establecimientos, 52 productos, 25 pedidos, 61 items de detalle, 25 pagos.';
GO
