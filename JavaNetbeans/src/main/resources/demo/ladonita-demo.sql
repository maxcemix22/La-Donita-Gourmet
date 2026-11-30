-- Base del MODO DEMO (H2). Generada a partir de BaseDatos/01_base_datos_ladonita.sql
-- + BaseDatos/04_datos_ejemplo_OPCIONAL.sql (fechas con funciones de H2).
-- Versión 1.1 · Carta de Bocaditos Noviembre – Diciembre 2026.
-- Si cambias el esquema, cambia también los scripts de BaseDatos/ (y viceversa).

-- ============================================
-- 1. CATEGORIA
-- ============================================
CREATE TABLE Categoria (
    id_categoria VARCHAR(6) PRIMARY KEY,
    nombre_categoria VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200),
    estado BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================
-- 2. CLIENTE
-- ============================================
CREATE TABLE Cliente (
    id_cliente VARCHAR(6) PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    telefono VARCHAR(15) NOT NULL,
    correo VARCHAR(100),
    direccion_referencia VARCHAR(200),
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE)
);

-- ============================================
-- 3. USUARIO
-- ============================================
CREATE TABLE Usuario (
    id_usuario VARCHAR(6) PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    dni VARCHAR(8) NOT NULL UNIQUE,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    contraseña VARCHAR(255) NOT NULL,
    rol ENUM('admin', 'empleado', 'repartidor') NOT NULL,
    telefono VARCHAR(15) NOT NULL,
    correo VARCHAR(100),
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    estado BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================
-- 4. PRODUCTO
-- precio = precio de referencia por unidad (bocadito). Los precios de venta
-- por presentación (x25, x50, x100) están en PresentacionProducto.
-- stock_disponible se cuenta en unidades (bocaditos).
-- ============================================
CREATE TABLE Producto (
    id_producto VARCHAR(6) PRIMARY KEY,
    id_categoria VARCHAR(6) NOT NULL,
    nombre_producto VARCHAR(100) NOT NULL,
    descripcion VARCHAR(300),
    precio DECIMAL(8,2) NOT NULL CHECK (precio >= 0),
    foto_url VARCHAR(255),
    stock_disponible INT NOT NULL DEFAULT 0 CHECK (stock_disponible >= 0),
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria)
);

-- ============================================
-- 5. PRESENTACION_PRODUCTO (carta: x 25 u, x 50 u, x 100 u)
-- ============================================
CREATE TABLE PresentacionProducto (
    id_producto VARCHAR(6) NOT NULL,
    unidades INT NOT NULL CHECK (unidades > 0),
    precio DECIMAL(8,2) NOT NULL CHECK (precio >= 0),
    PRIMARY KEY (id_producto, unidades),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

-- ============================================
-- 6. EMPLEADO
-- ============================================
CREATE TABLE Empleado (
    id_usuario VARCHAR(6) PRIMARY KEY,
    fecha_ingreso_laboral DATE NOT NULL,
    turno ENUM('mañana', 'tarde') NOT NULL,
    area_asignada VARCHAR(50) NOT NULL,
    sueldo DECIMAL(8,2) NOT NULL CHECK (sueldo >= 0),
    FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario)
);

-- ============================================
-- 7. REPARTIDOR
-- ============================================
CREATE TABLE Repartidor (
    id_usuario VARCHAR(6) PRIMARY KEY,
    fecha_ingreso_laboral DATE NOT NULL,
    placa_vehiculo VARCHAR(10) NOT NULL,
    tipo_vehiculo ENUM('moto', 'auto', 'bicicleta') NOT NULL,
    zona_reparto VARCHAR(100),
    licencia_conducir VARCHAR(20),
    FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario)
);

-- ============================================
-- 8. PEDIDO
-- ============================================
CREATE TABLE Pedido (
    id_pedido VARCHAR(6) PRIMARY KEY,
    id_cliente VARCHAR(6) NOT NULL,
    id_repartidor VARCHAR(6),
    fecha_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega_estimada DATETIME,
    estado_pedido ENUM('pendiente', 'en preparación', 'en camino', 'entregado') NOT NULL DEFAULT 'pendiente',
    tipo_pedido ENUM('normal', 'catering') NOT NULL,
    metodo_entrega ENUM('recojo en local', 'delivery') NOT NULL,
    direccion_entrega VARCHAR(200),
    total_pedido DECIMAL(8,2) NOT NULL DEFAULT 0 CHECK (total_pedido >= 0),
    observaciones VARCHAR(300),
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    FOREIGN KEY (id_repartidor) REFERENCES Usuario(id_usuario)
);

-- ============================================
-- 9. DETALLE_PEDIDO
-- cantidad = número de presentaciones (paquetes) pedidas
-- unidades_presentacion = bocaditos por paquete (25, 50, 100; 1 = venta por unidad)
-- precio_unitario = precio de la presentación al momento del pedido
-- ============================================
CREATE TABLE DetallePedido (
    id_detalle VARCHAR(6) PRIMARY KEY,
    id_pedido VARCHAR(6) NOT NULL,
    id_producto VARCHAR(6) NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    unidades_presentacion INT NOT NULL DEFAULT 1 CHECK (unidades_presentacion > 0),
    precio_unitario DECIMAL(8,2) NOT NULL CHECK (precio_unitario >= 0),
    subtotal DECIMAL(8,2) NOT NULL CHECK (subtotal >= 0),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

-- ============================================
-- 10. DATOS_EVENTO
-- ============================================
CREATE TABLE DatosEvento (
    id_pedido VARCHAR(6) PRIMARY KEY,
    fecha_evento DATE NOT NULL,
    hora_evento TIME,
    tipo_servicio VARCHAR(50) NOT NULL,
    cantidad_personas INT NOT NULL CHECK (cantidad_personas > 0),
    direccion_evento VARCHAR(200) NOT NULL,
    observaciones_evento VARCHAR(300),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido)
);

-- ============================================
-- CARTA DE BOCADITOS · NOVIEMBRE – DICIEMBRE 2026
-- 6 categorías · 46 bocaditos · precios por presentación de 25, 50 y 100 unidades
-- ============================================
INSERT INTO Categoria (id_categoria, nombre_categoria, descripcion) VALUES
('CAT001', 'Tapas clásicas', 'Bocaditos salados clásicos: canapés, causitas, enrollados, hojarascas y más.'),
('CAT002', 'Especialidades gourmet', 'Bocaditos salados de autor: canapés gourmet, mini caprese y miniquiches.'),
('CAT003', 'Sanguchitos y triples', 'Mini sánguches, croissants, dobles, triples, petipanes y wraps.'),
('CAT004', 'Calientes y fritos', 'Bocaditos calientes: brochetas, langostinos, miniempanaditas, tequeños y más.'),
('CAT005', 'Dulces clásicos', 'Bocaditos dulces tradicionales: alfajores, brownies, piononos y fresas con chocolate.'),
('CAT006', 'Postrecitos y shots', 'Minitartaletas, shots de postre de 2 oz y trufas.');

-- Stock inicial: 500 unidades (bocaditos) por producto. precio = precio x25 / 25.
INSERT INTO Producto (id_producto, id_categoria, nombre_producto, descripcion, precio, foto_url, stock_disponible) VALUES
('PRO001', 'CAT001', 'Canapés de Pizza Margarita', 'Base crocante con salsa de tomate, mozzarella y albahaca, al estilo de la clásica margarita.', 1.28, 'recursos/img/productos/PRO001.jpg', 500),
('PRO002', 'CAT001', 'Causitas de Pollo', 'Bocados de causa limeña de papa amarilla al ají, rellenos de pollo.', 1.40, 'recursos/img/productos/PRO002.jpg', 500),
('PRO003', 'CAT001', 'Enrollado de Hotdog', 'Hot dog envuelto en masa suave y dorado al horno. Favorito de grandes y chicos.', 1.40, 'recursos/img/productos/PRO003.jpg', 500),
('PRO004', 'CAT001', 'Hojarascas de Ají de Gallina', 'Masa hojaldrada y crocante rellena de ají de gallina cremoso.', 1.60, 'recursos/img/productos/PRO004.jpg', 500),
('PRO005', 'CAT001', 'Mini Brochetas de Queso, Jamón, Aceituna y Uva Verde', 'Pinchos frescos que combinan queso, jamón, aceituna y uva verde.', 2.20, 'recursos/img/productos/PRO005.jpg', 500),
('PRO006', 'CAT001', 'Mini Focaccia', 'Pancito italiano esponjoso con aceite de oliva y hierbas aromáticas.', 1.00, 'recursos/img/productos/PRO006.jpg', 500),
('PRO007', 'CAT002', 'Canapés de Pesto Genovés y Tomate Caramelizado', 'Pesto de albahaca con tomate caramelizado sobre base crocante.', 1.28, 'recursos/img/productos/PRO007.jpg', 500),
('PRO008', 'CAT002', 'Canapés de Queso Crema y Salmón Ahumado', 'Queso crema suave coronado con salmón ahumado.', 2.32, 'recursos/img/productos/PRO008.jpg', 500),
('PRO009', 'CAT002', 'Mini Caprese', 'Tomate, mozzarella y albahaca en versión bocadito.', 1.68, 'recursos/img/productos/PRO009.jpg', 500),
('PRO010', 'CAT002', 'Miniquiches (Lorraine o Pascualina)', 'Tartaletas horneadas de relleno cremoso: Lorraine o Pascualina. Indica el sabor en las observaciones.', 1.68, 'recursos/img/productos/PRO010.jpg', 500),
('PRO011', 'CAT003', 'Mini Cheeseburgers', 'Hamburguesitas con queso en pan suave.', 2.48, 'recursos/img/productos/PRO011.jpg', 500),
('PRO012', 'CAT003', 'Mini Croissant de Pollo y Durazno', 'Croissant relleno de pollo con durazno.', 2.40, 'recursos/img/productos/PRO012.jpg', 500),
('PRO013', 'CAT003', 'Mini Croissant de Pollo y Pecana', 'Croissant relleno de pollo con pecanas.', 2.48, 'recursos/img/productos/PRO013.jpg', 500),
('PRO014', 'CAT003', 'Mini Doble de Espinaca, Queso Crema y Tocino', 'Sanguchito doble de espinaca, queso crema y tocino.', 2.00, 'recursos/img/productos/PRO014.jpg', 500),
('PRO015', 'CAT003', 'Mini Doble de Huevo y Jamón', 'Sanguchito doble de huevo y jamón.', 1.60, 'recursos/img/productos/PRO015.jpg', 500),
('PRO016', 'CAT003', 'Mini Doble de Queso Crema y Aceituna', 'Sanguchito doble de queso crema y aceituna.', 1.92, 'recursos/img/productos/PRO016.jpg', 500),
('PRO017', 'CAT003', 'Mini Doble de Tocino, Pecana y Huevo', 'Sanguchito doble de tocino, pecana y huevo.', 1.92, 'recursos/img/productos/PRO017.jpg', 500),
('PRO018', 'CAT003', 'Mini Triples (Huevo / Palta / Tomate)', 'El clásico triple limeño de huevo, palta y tomate.', 2.32, 'recursos/img/productos/PRO018.jpg', 500),
('PRO019', 'CAT003', 'Mini Triples (Pollo / Jamón / Durazno)', 'Triple de pollo, jamón y durazno.', 2.56, 'recursos/img/productos/PRO019.jpg', 500),
('PRO020', 'CAT003', 'Mini Triples (Pollo / Jamón / Queso)', 'Triple de pollo, jamón y queso.', 2.32, 'recursos/img/productos/PRO020.jpg', 500),
('PRO021', 'CAT003', 'Petipán con Pollo', 'Pancito petipán relleno de pollo.', 1.40, 'recursos/img/productos/PRO021.jpg', 500),
('PRO022', 'CAT003', 'Petipán Mixto', 'Pancito petipán con jamón y queso.', 1.60, 'recursos/img/productos/PRO022.jpg', 500),
('PRO023', 'CAT003', 'Petipán Popeye', 'Pancito petipán con relleno a base de espinaca.', 1.68, 'recursos/img/productos/PRO023.jpg', 500),
('PRO024', 'CAT003', 'Wraps de Pollo Crispy', 'Wrap con pollo crocante y vegetales frescos.', 2.80, 'recursos/img/productos/PRO024.jpg', 500),
('PRO025', 'CAT004', 'Brochetas de Pollo y Pimientos a la Parrilla', 'Brochetas de pollo y pimientos a la parrilla.', 2.20, 'recursos/img/productos/PRO025.jpg', 500),
('PRO026', 'CAT004', 'Langostinos al Panko', 'Langostinos empanizados en panko, dorados y crocantes.', 2.56, 'recursos/img/productos/PRO026.jpg', 500),
('PRO027', 'CAT004', 'Miniempanaditas (Carne / Pollo)', 'Empanaditas de carne o de pollo. Indica el relleno en las observaciones.', 1.28, 'recursos/img/productos/PRO027.jpg', 500),
('PRO028', 'CAT004', 'Miniempanaditas (Pizza / BBQ) (Horneadas)', 'Empanaditas horneadas sabor pizza o BBQ. Indica el sabor en las observaciones.', 1.52, 'recursos/img/productos/PRO028.jpg', 500),
('PRO029', 'CAT004', 'Minispring Rolls (Cerdo o Pollo)', 'Rollitos primavera crocantes de cerdo o de pollo. Indica el relleno en las observaciones.', 2.20, 'recursos/img/productos/PRO029.jpg', 500),
('PRO030', 'CAT004', 'Muslitos de Pollo', 'Muslitos de pollo dorados, con envoltura para tomarlos fácilmente.', 2.32, 'recursos/img/productos/PRO030.jpg', 500),
('PRO031', 'CAT004', 'Tequeños de Ají de Gallina', 'Tequeños crocantes rellenos de ají de gallina.', 1.40, 'recursos/img/productos/PRO031.jpg', 500),
('PRO032', 'CAT004', 'Tequeños de Lomo Saltado', 'Tequeños crocantes rellenos de lomo saltado.', 1.40, 'recursos/img/productos/PRO032.jpg', 500),
('PRO033', 'CAT004', 'Tequeños de Queso Fresco', 'Tequeños crocantes rellenos de queso fresco.', 1.20, 'recursos/img/productos/PRO033.jpg', 500),
('PRO034', 'CAT004', 'Tequeños Venezolanos', 'Tequeños al estilo venezolano, rellenos de queso blanco.', 1.60, 'recursos/img/productos/PRO034.jpg', 500),
('PRO035', 'CAT005', 'Alfajores (3 cm)', 'Alfajores de 3 cm rellenos de manjar blanco y espolvoreados con azúcar en polvo.', 1.12, 'recursos/img/productos/PRO035.jpg', 500),
('PRO036', 'CAT005', 'Fresas con Chocolate', 'Fresas frescas bañadas en chocolate.', 1.60, 'recursos/img/productos/PRO036.jpg', 500),
('PRO037', 'CAT005', 'Minibanana Cake c/ Crema', 'Queque de plátano en porción mini, con crema.', 1.60, 'recursos/img/productos/PRO037.jpg', 500),
('PRO038', 'CAT005', 'Minibrownies (3 cm) c/ manjar', 'Brownies de chocolate de 3 cm con manjar blanco.', 1.28, 'recursos/img/productos/PRO038.jpg', 500),
('PRO039', 'CAT005', 'Minichocoalfajores', 'Alfajores mini bañados en chocolate.', 1.52, 'recursos/img/productos/PRO039.jpg', 500),
('PRO040', 'CAT005', 'Minipanqueques (2x unidad)', 'Panqueques mini con manjar blanco (2 por unidad).', 1.80, 'recursos/img/productos/PRO040.jpg', 500),
('PRO041', 'CAT005', 'Minipiononos', 'Pionono enrollado con manjar blanco, en porción mini.', 1.60, 'recursos/img/productos/PRO041.jpg', 500),
('PRO042', 'CAT006', 'Minitartaleta de Fresa / Limón', 'Tartaletas mini de fresa o de limón. Indica el sabor en las observaciones.', 1.40, 'recursos/img/productos/PRO042.jpg', 500),
('PRO043', 'CAT006', 'Shot de Cheesecake (Fresa / Maracuyá) (2 Oz)', 'Shot de cheesecake de 2 oz con fresa o maracuyá. Indica el sabor en las observaciones.', 3.20, 'recursos/img/productos/PRO043.jpg', 500),
('PRO044', 'CAT006', 'Shot de Pie de Limón (2 Oz)', 'Shot de pie de limón de 2 oz.', 2.40, 'recursos/img/productos/PRO044.jpg', 500),
('PRO045', 'CAT006', 'Shot de Tres Leches / Cheesecake Oreo / Tiramisú (2 Oz)', 'Shots de 2 oz de tres leches, cheesecake Oreo o tiramisú. Indica el sabor en las observaciones.', 3.40, 'recursos/img/productos/PRO045.jpg', 500),
('PRO046', 'CAT006', 'Trufas', 'Trufas de chocolate.', 1.40, 'recursos/img/productos/PRO046.jpg', 500);

INSERT INTO PresentacionProducto (id_producto, unidades, precio) VALUES
('PRO001', 25, 32.00),
('PRO001', 50, 60.00),
('PRO001', 100, 115.00),
('PRO002', 25, 35.00),
('PRO002', 50, 66.00),
('PRO002', 100, 128.00),
('PRO003', 25, 35.00),
('PRO003', 50, 68.00),
('PRO003', 100, 132.00),
('PRO004', 25, 40.00),
('PRO004', 50, 78.00),
('PRO004', 100, 154.00),
('PRO005', 25, 55.00),
('PRO005', 50, 105.00),
('PRO005', 100, 208.00),
('PRO006', 25, 25.00),
('PRO006', 50, 48.00),
('PRO006', 100, 94.00),
('PRO007', 25, 32.00),
('PRO007', 50, 62.00),
('PRO007', 100, 122.00),
('PRO008', 25, 58.00),
('PRO008', 50, 112.00),
('PRO008', 100, 220.00),
('PRO009', 25, 42.00),
('PRO009', 50, 82.00),
('PRO009', 100, 162.00),
('PRO010', 25, 42.00),
('PRO010', 50, 78.00),
('PRO010', 100, 152.00),
('PRO011', 25, 62.00),
('PRO011', 50, 120.00),
('PRO011', 100, 236.00),
('PRO012', 25, 60.00),
('PRO012', 50, 115.00),
('PRO012', 100, 225.00),
('PRO013', 25, 62.00),
('PRO013', 50, 120.00),
('PRO013', 100, 238.00),
('PRO014', 25, 50.00),
('PRO014', 50, 98.00),
('PRO014', 100, 194.00),
('PRO015', 25, 40.00),
('PRO015', 50, 78.00),
('PRO015', 100, 154.00),
('PRO016', 25, 48.00),
('PRO016', 50, 93.00),
('PRO016', 100, 185.00),
('PRO017', 25, 48.00),
('PRO017', 50, 88.00),
('PRO017', 100, 174.00),
('PRO018', 25, 58.00),
('PRO018', 50, 113.00),
('PRO018', 100, 223.00),
('PRO019', 25, 64.00),
('PRO019', 50, 124.00),
('PRO019', 100, 244.00),
('PRO020', 25, 58.00),
('PRO020', 50, 113.00),
('PRO020', 100, 223.00),
('PRO021', 25, 35.00),
('PRO021', 50, 68.00),
('PRO021', 100, 134.00),
('PRO022', 25, 40.00),
('PRO022', 50, 78.00),
('PRO022', 100, 150.00),
('PRO023', 25, 42.00),
('PRO023', 50, 82.00),
('PRO023', 100, 162.00),
('PRO024', 25, 70.00),
('PRO024', 50, 138.00),
('PRO024', 100, 274.00),
('PRO025', 25, 55.00),
('PRO025', 50, 104.00),
('PRO025', 100, 203.00),
('PRO026', 25, 64.00),
('PRO026', 50, 124.00),
('PRO026', 100, 244.00),
('PRO027', 25, 32.00),
('PRO027', 50, 60.00),
('PRO027', 100, 115.00),
('PRO028', 25, 38.00),
('PRO028', 50, 72.00),
('PRO028', 100, 138.00),
('PRO029', 25, 55.00),
('PRO029', 50, 105.00),
('PRO029', 100, 208.00),
('PRO030', 25, 58.00),
('PRO030', 50, 114.00),
('PRO030', 100, 226.00),
('PRO031', 25, 35.00),
('PRO031', 50, 65.00),
('PRO031', 100, 125.00),
('PRO032', 25, 35.00),
('PRO032', 50, 65.00),
('PRO032', 100, 125.00),
('PRO033', 25, 30.00),
('PRO033', 50, 56.00),
('PRO033', 100, 108.00),
('PRO034', 25, 40.00),
('PRO034', 50, 78.00),
('PRO034', 100, 154.00),
('PRO035', 25, 28.00),
('PRO035', 50, 54.00),
('PRO035', 100, 106.00),
('PRO036', 25, 40.00),
('PRO036', 50, 76.00),
('PRO036', 100, 148.00),
('PRO037', 25, 40.00),
('PRO037', 50, 78.00),
('PRO037', 100, 154.00),
('PRO038', 25, 32.00),
('PRO038', 50, 60.00),
('PRO038', 100, 116.00),
('PRO039', 25, 38.00),
('PRO039', 50, 72.00),
('PRO039', 100, 140.00),
('PRO040', 25, 45.00),
('PRO040', 50, 88.00),
('PRO040', 100, 174.00),
('PRO041', 25, 40.00),
('PRO041', 50, 78.00),
('PRO041', 100, 154.00),
('PRO042', 25, 35.00),
('PRO042', 50, 68.00),
('PRO042', 100, 134.00),
('PRO043', 25, 80.00),
('PRO043', 50, 156.00),
('PRO043', 100, 308.00),
('PRO044', 25, 60.00),
('PRO044', 50, 116.00),
('PRO044', 100, 228.00),
('PRO045', 25, 85.00),
('PRO045', 50, 166.00),
('PRO045', 100, 328.00),
('PRO046', 25, 35.00),
('PRO046', 50, 68.00),
('PRO046', 100, 134.00);

-- ============================================
-- PERSONAL INICIAL
-- Contraseñas protegidas con PBKDF2: Admin2026! / Empleado2026! / Reparto2026!
-- CÁMBIALAS desde 'Mi perfil' apenas entres por primera vez.
-- ============================================
INSERT INTO Usuario (id_usuario, nombres, apellidos, dni, usuario, contraseña, rol, telefono, correo) VALUES
('USR001', 'Dario', 'Doñita', '70123456', 'admin_donita', 'pbkdf2$120000$xmfxknFQS+6/rKNZwSlVUw==$C8zQ4AUzdxS3LhPbvQZp8kJ/cGtsXHUNMM0bP6a3lW0=', 'admin', '999111222', 'admin@ladonitagourmet.com'),
('USR002', 'Carlos', 'Pérez', '70654321', 'cperez_emp', 'pbkdf2$120000$T0brEPzvIHINiGVPCISQAg==$KukfENOKpS6wDO40MCblerNA3fb5UWfg4JXjni857xE=', 'empleado', '999333444', 'cperez@ladonitagourmet.com'),
('USR003', 'Jorge', 'Salas', '70987654', 'jsalas_rep', 'pbkdf2$120000$AR+4jyPsOhbsH57RG/Fuug==$hWkMejwz7jLcYoZOrJaQ0y4ATEvZiL747gIxFliomJc=', 'repartidor', '999555666', 'jsalas@ladonitagourmet.com');

INSERT INTO Empleado (id_usuario, fecha_ingreso_laboral, turno, area_asignada, sueldo) VALUES
('USR002', '2026-01-15', 'mañana', 'cocina', 1200.00);

INSERT INTO Repartidor (id_usuario, fecha_ingreso_laboral, placa_vehiculo, tipo_vehiculo, zona_reparto, licencia_conducir) VALUES
('USR003', '2026-03-01', 'ABC-123', 'moto', 'Lima Norte', 'Q12345678');

-- Repartidor adicional (contraseña: Reparto2026!)
INSERT INTO Usuario (id_usuario, nombres, apellidos, dni, usuario, `contraseña`, rol, telefono, correo) VALUES ('USR004', 'Miguel', 'Ramos Paredes', '71234567', 'mramos_rep', 'pbkdf2$120000$AR+4jyPsOhbsH57RG/Fuug==$hWkMejwz7jLcYoZOrJaQ0y4ATEvZiL747gIxFliomJc=', 'repartidor', '999777888', 'mramos@ladonitagourmet.com');
INSERT INTO Repartidor (id_usuario, fecha_ingreso_laboral, placa_vehiculo, tipo_vehiculo, zona_reparto, licencia_conducir) VALUES ('USR004', '2026-05-10', 'XYZ-789', 'moto', 'Lima Centro y Sur', 'Q87654321');

-- Clientes de ejemplo
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI001', 'Maria', 'Lorenzo', '987654321', 'mariloren@gmail.com', 'Av. Los Olivos 123, Lima');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI002', 'Lucía', 'Ramírez Torres', '912345678', 'lucia.ramirez@gmail.com', 'Jr. Las Flores 456, Surco');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI003', 'José', 'Quispe Mamani', '923456789', NULL, 'Av. Universitaria 1200, Los Olivos');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI004', 'Andrea', 'Salazar Vega', '934567890', 'andrea.sv@hotmail.com', 'Calle Los Pinos 88, Miraflores');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI005', 'Universidad', 'César Vallejo (Eventos)', '945678901', 'eventos@ucv.edu.pe', 'Av. Alfredo Mendiola 6232, Los Olivos');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI006', 'Rosa', 'Huamán Flores', '956789012', NULL, 'Mz. B Lt. 4, San Martín de Porres');
INSERT INTO Cliente (id_cliente, nombres, apellidos, telefono, correo, direccion_referencia) VALUES ('CLI007', 'Diego', 'Fernández Ruiz', '967890123', 'diego.fr@gmail.com', 'Av. Javier Prado 2450, San Borja');

-- Pedidos de ejemplo con la carta Nov–Dic 2026 (fechas relativas a hoy, para que los reportes tengan datos)
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED001', 'CLI001', 'USR003', DATEADD('HOUR', 10, DATEADD('DAY', -25, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 18, DATEADD('DAY', -22, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'catering', 'delivery', 'Av. Los Olivos 123, Lima', 247.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET001', 'PED001', 'PRO002', 1, 100, 128.00, 128.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET002', 'PED001', 'PRO031', 1, 50, 65.00, 65.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET003', 'PED001', 'PRO035', 1, 50, 54.00, 54.00);
INSERT INTO DatosEvento (id_pedido, fecha_evento, hora_evento, tipo_servicio, cantidad_personas, direccion_evento) VALUES ('PED001', DATEADD('DAY', -22, CURRENT_DATE), '18:00:00', 'Cumpleaños', 30, 'Av. Los Olivos 123, Lima');
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED002', 'CLI002', 'USR003', DATEADD('HOUR', 11, DATEADD('DAY', -20, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 13, DATEADD('DAY', -20, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'delivery', 'Jr. Las Flores 456, Surco', 136.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET004', 'PED002', 'PRO002', 1, 50, 66.00, 66.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET005', 'PED002', 'PRO031', 2, 25, 35.00, 70.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED003', 'CLI003', NULL, DATEADD('HOUR', 16, DATEADD('DAY', -18, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 18, DATEADD('DAY', -18, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'recojo en local', NULL, 60.00, 'Miniempanaditas de carne');
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET006', 'PED003', 'PRO027', 1, 50, 60.00, 60.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED004', 'CLI004', 'USR004', DATEADD('HOUR', 10, DATEADD('DAY', -15, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 12, DATEADD('DAY', -15, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'delivery', 'Calle Los Pinos 88, Miraflores', 75.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET007', 'PED004', 'PRO036', 1, 25, 40.00, 40.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET008', 'PED004', 'PRO046', 1, 25, 35.00, 35.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED005', 'CLI005', 'USR003', DATEADD('HOUR', 9, DATEADD('DAY', -12, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 10, DATEADD('DAY', -10, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'catering', 'delivery', 'Auditorio principal UCV, Los Olivos', 660.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET009', 'PED005', 'PRO018', 1, 100, 223.00, 223.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET010', 'PED005', 'PRO020', 1, 100, 223.00, 223.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET011', 'PED005', 'PRO033', 1, 100, 108.00, 108.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET012', 'PED005', 'PRO035', 1, 100, 106.00, 106.00);
INSERT INTO DatosEvento (id_pedido, fecha_evento, hora_evento, tipo_servicio, cantidad_personas, direccion_evento) VALUES ('PED005', DATEADD('DAY', -10, CURRENT_DATE), '10:00:00', 'Reunión corporativa', 80, 'Auditorio principal UCV, Los Olivos');
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED006', 'CLI006', NULL, DATEADD('HOUR', 18, DATEADD('DAY', -9, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 20, DATEADD('DAY', -9, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'recojo en local', NULL, 97.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET013', 'PED006', 'PRO011', 1, 25, 62.00, 62.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET014', 'PED006', 'PRO003', 1, 25, 35.00, 35.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED007', 'CLI007', 'USR004', DATEADD('HOUR', 12, DATEADD('DAY', -6, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 14, DATEADD('DAY', -6, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'delivery', 'Av. Javier Prado 2450, San Borja', 144.00, 'Shots de maracuyá');
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET015', 'PED007', 'PRO026', 1, 25, 64.00, 64.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET016', 'PED007', 'PRO043', 1, 25, 80.00, 80.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED008', 'CLI002', NULL, DATEADD('HOUR', 17, DATEADD('DAY', -5, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 19, DATEADD('DAY', -5, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'recojo en local', NULL, 32.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET017', 'PED008', 'PRO038', 1, 25, 32.00, 32.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED009', 'CLI003', 'USR003', DATEADD('HOUR', 13, DATEADD('DAY', -4, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 15, DATEADD('DAY', -4, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'delivery', 'Av. Universitaria 1200, Los Olivos', 113.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET018', 'PED009', 'PRO015', 1, 50, 78.00, 78.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET019', 'PED009', 'PRO021', 1, 25, 35.00, 35.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED010', 'CLI004', NULL, DATEADD('HOUR', 11, DATEADD('DAY', -3, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 13, DATEADD('DAY', -3, CAST(CURRENT_DATE AS TIMESTAMP))), 'entregado', 'normal', 'recojo en local', NULL, 50.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET020', 'PED010', 'PRO006', 2, 25, 25.00, 50.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED011', 'CLI007', 'USR004', DATEADD('HOUR', 15, DATEADD('DAY', -2, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 17, DATEADD('DAY', -2, CAST(CURRENT_DATE AS TIMESTAMP))), 'en camino', 'normal', 'delivery', 'Av. Javier Prado 2450, San Borja', 105.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET021', 'PED011', 'PRO024', 1, 25, 70.00, 70.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET022', 'PED011', 'PRO032', 1, 25, 35.00, 35.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED012', 'CLI006', NULL, DATEADD('HOUR', 10, DATEADD('DAY', -1, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 12, DATEADD('DAY', -1, CAST(CURRENT_DATE AS TIMESTAMP))), 'en preparación', 'normal', 'recojo en local', NULL, 118.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET023', 'PED012', 'PRO004', 1, 50, 78.00, 78.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET024', 'PED012', 'PRO041', 1, 25, 40.00, 40.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED013', 'CLI002', 'USR003', DATEADD('HOUR', 19, DATEADD('DAY', -1, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 18, DATEADD('DAY', 4, CAST(CURRENT_DATE AS TIMESTAMP))), 'en preparación', 'catering', 'delivery', 'Jr. Las Flores 456, Surco', 206.00, 'Miniquiches Lorraine; tartaletas de fresa');
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET025', 'PED013', 'PRO001', 1, 50, 60.00, 60.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET026', 'PED013', 'PRO010', 1, 50, 78.00, 78.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET027', 'PED013', 'PRO042', 1, 50, 68.00, 68.00);
INSERT INTO DatosEvento (id_pedido, fecha_evento, hora_evento, tipo_servicio, cantidad_personas, direccion_evento) VALUES ('PED013', DATEADD('DAY', 4, CURRENT_DATE), '18:00:00', 'Baby shower', 35, 'Jr. Las Flores 456, Surco');
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED014', 'CLI005', NULL, DATEADD('HOUR', 9, DATEADD('DAY', 0, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 16, DATEADD('DAY', 9, CAST(CURRENT_DATE AS TIMESTAMP))), 'pendiente', 'catering', 'delivery', 'Campus UCV, Los Olivos', 938.00, 'Shots surtidos: tres leches y tiramisú');
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET028', 'PED014', 'PRO019', 1, 100, 244.00, 244.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET029', 'PED014', 'PRO030', 1, 100, 226.00, 226.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET030', 'PED014', 'PRO045', 1, 100, 328.00, 328.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET031', 'PED014', 'PRO039', 1, 100, 140.00, 140.00);
INSERT INTO DatosEvento (id_pedido, fecha_evento, hora_evento, tipo_servicio, cantidad_personas, direccion_evento) VALUES ('PED014', DATEADD('DAY', 9, CURRENT_DATE), '16:00:00', 'Graduación', 120, 'Campus UCV, Los Olivos');
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED015', 'CLI003', NULL, DATEADD('HOUR', 11, DATEADD('DAY', 0, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 13, DATEADD('DAY', 0, CAST(CURRENT_DATE AS TIMESTAMP))), 'pendiente', 'normal', 'recojo en local', NULL, 30.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET032', 'PED015', 'PRO033', 1, 25, 30.00, 30.00);
INSERT INTO Pedido (id_pedido, id_cliente, id_repartidor, fecha_pedido, fecha_entrega_estimada, estado_pedido, tipo_pedido, metodo_entrega, direccion_entrega, total_pedido, observaciones) VALUES ('PED016', 'CLI004', NULL, DATEADD('HOUR', 12, DATEADD('DAY', 0, CAST(CURRENT_DATE AS TIMESTAMP))), DATEADD('HOUR', 14, DATEADD('DAY', 0, CAST(CURRENT_DATE AS TIMESTAMP))), 'pendiente', 'normal', 'delivery', 'Calle Los Pinos 88, Miraflores', 95.00, NULL);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET033', 'PED016', 'PRO012', 1, 25, 60.00, 60.00);
INSERT INTO DetallePedido (id_detalle, id_pedido, id_producto, cantidad, unidades_presentacion, precio_unitario, subtotal) VALUES ('DET034', 'PED016', 'PRO046', 1, 25, 35.00, 35.00);
