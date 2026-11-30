-- ============================================================
-- La Doñita Gourmet - Actualización del sistema (versión 1.1)
-- Ejecutar DESPUÉS de 01_base_datos_ladonita.sql. Se puede ejecutar más de una vez
-- (cada paso revisa primero si ya está aplicado).
--   mysql -u root -p < BaseDatos/02_actualizacion_sistema.sql
-- En una base creada con la versión 1.0 deja lista la ESTRUCTURA nueva (presentaciones x25/x50/x100)
-- sin borrar pedidos. La carta Nov–Dic 2026 (categorías y productos) se carga con 01 en una base nueva:
-- ver "Pasar de la versión 1.0 a la 1.1" en BaseDatos/README.md.
-- ============================================================
USE ladonita_gourmet;

-- 1. Columna foto_url en Producto (la usa el catálogo y el mantenimiento de productos)
SET @existe := (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = 'producto' AND COLUMN_NAME = 'foto_url');
SET @sql := IF(@existe = 0, 'ALTER TABLE Producto ADD COLUMN foto_url VARCHAR(255) NULL AFTER precio', 'SELECT 1');
PREPARE paso FROM @sql; EXECUTE paso; DEALLOCATE PREPARE paso;

-- 1b. Fotos de la carta: cada producto usa recursos/img/productos/<id_producto>.jpg.
-- No pisa las fotos subidas desde el panel (imagenes/...) ni las URL https propias.
UPDATE Producto
   SET foto_url = CONCAT('recursos/img/productos/', id_producto, '.jpg')
 WHERE id_producto REGEXP '^PRO[0-9]{3}$'
   AND (foto_url IS NULL OR foto_url = '' OR foto_url LIKE 'recursos/img/productos/%');

-- 2. Presentaciones de venta de la carta (x 25 u, x 50 u, x 100 u)
CREATE TABLE IF NOT EXISTS PresentacionProducto (
    id_producto VARCHAR(6) NOT NULL,
    unidades INT NOT NULL CHECK (unidades > 0),
    precio DECIMAL(8,2) NOT NULL CHECK (precio >= 0),
    PRIMARY KEY (id_producto, unidades),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

-- 3. Unidades de la presentación vendida en cada línea del pedido (1 = venta por unidad)
SET @existe := (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = 'detallepedido' AND COLUMN_NAME = 'unidades_presentacion');
SET @sql := IF(@existe = 0, 'ALTER TABLE DetallePedido ADD COLUMN unidades_presentacion INT NOT NULL DEFAULT 1 AFTER cantidad', 'SELECT 1');
PREPARE paso FROM @sql; EXECUTE paso; DEALLOCATE PREPARE paso;

-- 4. Índices para las búsquedas del panel y los reportes
SET @existe := (SELECT COUNT(*) FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = 'pedido' AND INDEX_NAME = 'idx_pedido_estado');
SET @sql := IF(@existe = 0, 'CREATE INDEX idx_pedido_estado ON Pedido (estado_pedido)', 'SELECT 1');
PREPARE paso FROM @sql; EXECUTE paso; DEALLOCATE PREPARE paso;
SET @existe := (SELECT COUNT(*) FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = 'pedido' AND INDEX_NAME = 'idx_pedido_fecha');
SET @sql := IF(@existe = 0, 'CREATE INDEX idx_pedido_fecha ON Pedido (fecha_pedido)', 'SELECT 1');
PREPARE paso FROM @sql; EXECUTE paso; DEALLOCATE PREPARE paso;
SET @existe := (SELECT COUNT(*) FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = 'cliente' AND INDEX_NAME = 'idx_cliente_telefono');
SET @sql := IF(@existe = 0, 'CREATE INDEX idx_cliente_telefono ON Cliente (telefono)', 'SELECT 1');
PREPARE paso FROM @sql; EXECUTE paso; DEALLOCATE PREPARE paso;

-- 5. Contraseñas de los usuarios iniciales
-- Solo convierte a PBKDF2 las que todavía están en texto o con el hash antiguo: si ya cambiaste
-- la contraseña desde 'Mi perfil', este paso NO la toca (antes se reiniciaba al repetir el script).
-- Valores iniciales: Admin2026! / Empleado2026! / Reparto2026!  → CÁMBIALAS al entrar por primera vez.
UPDATE Usuario SET `contraseña` = 'pbkdf2$120000$xmfxknFQS+6/rKNZwSlVUw==$C8zQ4AUzdxS3LhPbvQZp8kJ/cGtsXHUNMM0bP6a3lW0='
 WHERE usuario = 'admin_donita' AND `contraseña` NOT LIKE 'pbkdf2$%';
UPDATE Usuario SET `contraseña` = 'pbkdf2$120000$T0brEPzvIHINiGVPCISQAg==$KukfENOKpS6wDO40MCblerNA3fb5UWfg4JXjni857xE='
 WHERE usuario = 'cperez_emp' AND `contraseña` NOT LIKE 'pbkdf2$%';
UPDATE Usuario SET `contraseña` = 'pbkdf2$120000$AR+4jyPsOhbsH57RG/Fuug==$hWkMejwz7jLcYoZOrJaQ0y4ATEvZiL747gIxFliomJc='
 WHERE usuario = 'jsalas_rep' AND `contraseña` NOT LIKE 'pbkdf2$%';
