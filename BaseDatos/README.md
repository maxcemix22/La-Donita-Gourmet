# BaseDatos

Scripts de MySQL 8.0.13 o superior (también funcionan en TiDB Cloud). Versión **1.1 · Carta de Bocaditos Noviembre – Diciembre 2026**.
Ejecutar **en este orden**:

| Script | Qué hace | ¿Obligatorio? |
|---|---|---|
| `01_base_datos_ladonita.sql` | Crea la base `ladonita_gourmet`, las **10 tablas** y la **carta real**: 6 categorías, 46 bocaditos y sus 138 presentaciones (x 25, x 50 y x 100 unidades), más el personal inicial (admin, empleado, repartidor) con contraseñas PBKDF2 | Sí |
| `02_actualizacion_sistema.sql` | Deja la estructura al día (`foto_url`, tabla `PresentacionProducto`, columna `DetallePedido.unidades_presentacion`, índices) y protege las contraseñas iniciales. Se puede ejecutar más de una vez y **no reinicia** contraseñas ya cambiadas | Sí |
| `03_reportes.sql` | Crea las vistas de los reportes R01–R08 para consultarlas desde Workbench | Opcional |
| `04_datos_ejemplo_OPCIONAL.sql` | **Nuevo script de ejemplos**: 1 repartidor adicional, 7 clientes y 16 pedidos (normales y de catering) armados con la carta real y sus presentaciones | **Solo pruebas o capacitación**, nunca en la base real del negocio |

```bash
mysql -u root -p < 01_base_datos_ladonita.sql
mysql -u root -p < 02_actualizacion_sistema.sql
mysql -u root -p < 03_reportes.sql
mysql -u root -p < 04_datos_ejemplo_OPCIONAL.sql   # solo para pruebas
```

## Cómo se guarda la carta

| Tabla | Qué guarda |
|---|---|
| `Categoria` | CAT001 Tapas clásicas · CAT002 Especialidades gourmet · CAT003 Sanguchitos y triples · CAT004 Calientes y fritos · CAT005 Dulces clásicos · CAT006 Postrecitos y shots |
| `Producto` | Cada bocadito (PRO001–PRO046). `precio` = precio de referencia por unidad (precio x25 ÷ 25) y `stock_disponible` = bocaditos disponibles |
| `PresentacionProducto` | Precio de cada presentación de la carta: `(id_producto, unidades, precio)`, por ejemplo `('PRO002', 50, 66.00)` = Causitas de Pollo x 50 u a S/ 66 |
| `DetallePedido` | `cantidad` = número de presentaciones, `unidades_presentacion` = 25, 50 o 100 (1 = venta por unidad) y `precio_unitario` = precio de la presentación al momento del pedido. Un pedido de 2 × x 50 u descuenta 100 bocaditos del stock |

Los "Postres a medida" (tortas y postres premium) no tienen precio fijo: se cotizan por WhatsApp desde la tienda.

## Pasar de la versión 1.0 a la 1.1

La carta real reemplaza a los productos de prueba de la versión 1.0 (empanadas, boxes, catering x persona) y usa los
mismos códigos `PRO001`…, así que **no se mezcla** con una base 1.0 que ya tenga pedidos de prueba. Si tu base (local o
TiDB) solo tiene datos de prueba:

```bash
mysqldump -u root -p ladonita_gourmet > respaldo_v1_0.sql      # 1. respaldo, por si acaso
mysql -u root -p -e "DROP DATABASE ladonita_gourmet"           # 2. borra la base de prueba
mysql -u root -p < 01_base_datos_ladonita.sql                   # 3. crea la base con la carta real
mysql -u root -p < 02_actualizacion_sistema.sql
mysql -u root -p < 03_reportes.sql
```

Si la base ya tuviera pedidos reales, ejecuta solo `02_actualizacion_sistema.sql` (agrega la estructura nueva sin borrar
nada) y carga la carta desde el panel (*Productos → Nuevo producto*, con los precios x 25 / x 50 / x 100).

## Modo demo

El **modo demo** de la aplicación (sin MySQL) no usa estos scripts: usa una base H2 que se carga desde
`JavaNetbeans/src/main/resources/demo/ladonita-demo.sql` (01 + 04 con funciones de fecha de H2). Ese archivo debe
quedarse ahí porque se lee desde el classpath. Si en tu PC quedó una base demo de la versión 1.0, la aplicación la
recrea sola al arrancar.
