# JavaNetbeans

Proyecto Maven (Java 17+, Jakarta Servlet 6, JSP/JSTL) · versión 1.1. La parte web (JSP, CSS, JS e imágenes) está en `../PaginaWeb`.

## Abrir y ejecutar
- **NetBeans:** *File → Open Project* → esta carpeta → **Run (F6)**. Levanta Jetty en http://localhost:8080/ladonita.
  Para probar sin MySQL: clic derecho al proyecto → *Run Maven → Ejecutar en modo DEMO*.
- **Consola:** `mvn jetty:run` (otro puerto: `-Djetty.port=8081`). Generar el WAR: `mvn clean package` → `target/ladonita.war`.
- **Doble clic:** `EJECUTAR.bat` en la raíz del repositorio.

## Configuración
`src/main/resources/db.properties`: `db.modo` (`mysql` o `demo`), conexión a MySQL, `app.url`, `app.whatsapp`, correo
(`mail.*`) y WhatsApp automático (`whatsapp.*`). Cada clave se puede sobrescribir con variables de entorno `LADONITA_*`
(ver README de la raíz y `db.properties.example`). No escribas contraseñas ni tokens en el archivo: usa variables de entorno.

## Paquetes nuevos en la versión 1.1
- `modelo/entidades/Presentacion`: presentaciones de la carta (x 25, x 50, x 100 unidades).
- `util/Notificador`, `util/Correo`, `util/WhatsApp`: avisos por correo y WhatsApp al cliente y al repartidor.

La primera vez Maven descarga las dependencias, así que necesita internet.
