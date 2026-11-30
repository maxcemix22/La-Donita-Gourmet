# La Doñita Gourmet — Sistema Web de Gestión y Reserva de Pedidos

Proyecto Integrador I · **Versión 1.1** · Carta de Bocaditos Noviembre – Diciembre 2026

Sistema web para el servicio de catering y bocaditos de La Doñita Gourmet: los clientes arman su pedido desde la carta
(bocaditos por 25, 50 o 100 unidades, pedido normal o de catering, con recojo o delivery) y el personal lo atiende desde un
panel interno con inventario, clientes, usuarios, reportes y avisos automáticos por correo y WhatsApp.

**Tecnologías:** Java 17+ · Jakarta Servlet 6 / JSP + JSTL · MySQL 8 / TiDB (o H2 en modo demo) · Bootstrap 5 · Maven · MVC + DAO · Jakarta Mail · API de WhatsApp Cloud

> 📘 **Manual completo** de instalación, mantenimiento y uso en la carpeta `docs`.

---

## Novedades de la versión 1.1

| Área | Cambio |
|---|---|
| **Carta real** | Las 6 secciones y los 46 bocaditos de la *Carta de Bocaditos Nov–Dic 2026*, cada uno con sus precios **x 25 u, x 50 u y x 100 u**. El cliente elige la presentación en la tarjeta del producto y el stock se descuenta en bocaditos (2 × x 50 u = 100). Nuevas secciones *Postres a medida* y *Diseñemos tu evento* (cotización por WhatsApp). |
| **Marca** | Logo nuevo (vino #7A1E21) en la tienda, el panel, el login, el favicon y los correos; colores y fotos tomados de la carta. Contacto: 937 227 925 · 940 309 527 · ladonitagourmet8@gmail.com · IG @la_donita_gourmet. |
| **Formulario de pedido** | La *dirección de referencia* de "1. Tus datos" se copia sola en la *dirección del evento* (al elegir Catering) y en la *dirección de entrega* (al elegir Delivery). En catering con delivery la entrega sigue a la dirección del evento. Si el cliente escribe otra dirección, se respeta. |
| **Avisos al cliente** | Correo y/o WhatsApp automáticos al registrar el pedido, cuando el negocio lo **confirma** (En preparación), cuando sale a reparto o está listo para recoger y cuando se entrega. Incluyen el enlace de seguimiento con el código ya escrito. |
| **Aviso al repartidor** | Al asignarle un pedido recibe un WhatsApp con la dirección, el cliente y el **enlace directo al pedido**; si no tiene sesión, el login lo devuelve a ese pedido. En el detalle ve un botón "Ver en Google Maps". Sin API configurada, el panel muestra el botón "Avisar por WhatsApp" (wa.me) con el mismo mensaje. |
| **Defectos corregidos** | DEF-01 (aviso al cliente), DEF-02 (FAQ), DEF-03 ("1 delicia"), DEF-04 ("1 persona"), DEF-05 (mismo teléfono con otro nombre), DEF-06 (mensaje 403 del reporte) y DEF-07 (fecha y hora pegadas en R02). |
| **Seguridad** | HZ-01 dependencias actualizadas · HZ-02 límite de consultas de seguimiento por IP · HZ-03 CSP y HSTS · HZ-04 cookie SameSite/Secure · HZ-05 sin versión del servidor · HZ-06 SRI en Bootstrap. |
| **Despliegue** | `Dockerfile` real en la raíz (antes `Dockerfile.txt`), `.dockerignore`, scripts SQL v1.1 y nuevo script de ejemplos. |

---

## Inicio rápido (sin instalar MySQL)

1. Clona o descomprime el repositorio.
2. Doble clic en **`EJECUTAR.bat`** y presiona **Enter** (opción 2, modo demo). La primera vez tarda unos minutos porque descarga dependencias.
3. Se abre **http://localhost:8080/ladonita** con la carta real y pedidos de ejemplo. El panel interno está en **/login** (enlace *Acceso del personal* al pie de la tienda).

| Usuario | Contraseña | Rol |
|---|---|---|
| `admin_donita` | `Admin2026!` | Administrador |
| `cperez_emp` | `Empleado2026!` | Empleado |
| `jsalas_rep` / `mramos_rep` | `Reparto2026!` | Repartidor |

> Son usuarios de prueba. Cambia sus contraseñas desde *Mi perfil* antes de usar el sistema con clientes reales.
> Si ya tenías una base demo de la versión 1.0, la aplicación la recrea sola con la carta nueva.

---

## Qué incluye

**Zona pública (sin cuenta):** carta con filtro por sección y búsqueda, selector de presentación (x 25 / x 50 / x 100 u),
carrito que respeta el stock, pedido normal o catering (recojo o delivery) con direcciones autocompletadas, correo de
confirmación, envío del resumen por WhatsApp, seguimiento con código + celular, *Postres a medida* y cotización de eventos.

**Panel interno (por rol):**

| Módulo | Administrador | Empleado | Repartidor |
|---|:-:|:-:|:-:|
| Inicio con indicadores | ✔ | ✔ | — |
| Pedidos y cambio de estado (avisa al cliente) | Todo | Avanza el estado | Solo sus entregas |
| Asignar repartidor (le avisa por WhatsApp) | ✔ | ✔ | — |
| Inventario y ajuste de stock (en bocaditos) | ✔ | ✔ | — |
| Clientes | ✔ | ✔ | — |
| Productos (precios x 25 / x 50 / x 100), categorías, usuarios | ✔ | — | — |
| Reportes R01–R08 (Excel, CSV, impresión) | Todos | R02, R04, R06, R07 | R07, R08 (propios) |
| Mi perfil (cambiar contraseña) | ✔ | ✔ | ✔ |

### La carta en el sistema

| Código | Sección de la carta | Bocaditos |
|---|---|---|
| CAT001 | Tapas clásicas | 6 |
| CAT002 | Especialidades gourmet | 4 |
| CAT003 | Sanguchitos y triples | 14 |
| CAT004 | Calientes y fritos | 10 |
| CAT005 | Dulces clásicos | 7 |
| CAT006 | Postrecitos y shots | 5 |

Cada bocadito (PRO001–PRO046) tiene tres presentaciones en la tabla `PresentacionProducto`. Para cambiar precios o agregar
productos: *Panel → Productos → Editar* (campos "x 25 u", "x 50 u" y "x 100 u"). Un producto sin presentaciones se vende
por unidad. Los bocaditos con dos sabores (ej. *Miniempanaditas (Carne / Pollo)*) indican que el cliente escriba el sabor
en *Observaciones*.

---

## Instalación con MySQL / TiDB

1. Ejecuta en **MySQL 8.0.13 o superior** (o TiDB Cloud), en orden, los scripts de `BaseDatos/`:
   - `01_base_datos_ladonita.sql`: base `ladonita_gourmet`, 10 tablas, la carta real y el personal inicial.
   - `02_actualizacion_sistema.sql`: estructura al día, índices y contraseñas PBKDF2. Se puede repetir y no reinicia contraseñas ya cambiadas.
   - `03_reportes.sql` *(opcional)*: vistas R01–R08 para Workbench.
   - `04_datos_ejemplo_OPCIONAL.sql`: **nuevo script de ejemplos** (7 clientes y 16 pedidos con la carta real). Solo pruebas o capacitación.
2. Configura la conexión con variables de entorno (recomendado) o en `JavaNetbeans/src/main/resources/db.properties`
   (`db.modo=mysql`, `db.user`, `db.password`).
3. Ejecuta el proyecto:

| Entorno | Cómo |
|---|---|
| **Doble clic** | `EJECUTAR.bat` → opción 1 (MySQL) o 2 (demo) |
| **NetBeans** | *Open Project* → carpeta `JavaNetbeans` → **Run (F6)** |
| **VS Code** | Abre la raíz del repositorio → *Terminal → Run Task* → "Ejecutar La Doñita…" |
| **Consola** | En `JavaNetbeans`: `mvn jetty:run` (otro puerto: `-Djetty.port=8081`) |
| **Tomcat 10.1+ / GlassFish 7** | En `JavaNetbeans`: `mvn clean package` → desplegar `target/ladonita.war` |
| **Docker / Render** | `docker build -t ladonita .` en la raíz → ver "Despliegue en Render" |

**¿Vienes de la versión 1.0?** La carta reemplaza a los productos de prueba (empanadas, boxes). Si tu base solo tiene datos
de prueba, respáldala con `mysqldump`, bórrala y vuelve a ejecutar 01, 02 y 03. El detalle está en `BaseDatos/README.md`.

---

## Configuración

Cada clave de `db.properties` se puede reemplazar con una variable de entorno, que tiene prioridad.
**No subas contraseñas ni tokens a GitHub**: usa variables de entorno.

| Clave | Variable de entorno | Uso |
|---|---|---|
| `db.modo` | `LADONITA_DB_MODO` | `mysql` o `demo` |
| `db.url` · `db.user` · `db.password` | `LADONITA_DB_URL` · `_USER` · `_PASSWORD` | Conexión a MySQL / TiDB (en TiDB usa `sslMode=VERIFY_IDENTITY`) |
| `app.url` | `LADONITA_APP_URL` | Dirección pública (ej. `https://ladonita.onrender.com`). Se usa en los enlaces de los correos y WhatsApp |
| `app.whatsapp` | `LADONITA_APP_WHATSAPP` | WhatsApp del negocio (por defecto `51937227925`) |
| `app.cookie_segura` | `LADONITA_APP_COOKIE_SEGURA` | `true` con HTTPS (cookie de sesión Secure) |
| `app.imagenes` | `LADONITA_APP_IMAGENES` | Carpeta de fotos subidas |
| `mail.host` · `mail.port` | `LADONITA_MAIL_HOST` · `_PORT` | Servidor SMTP (Gmail: `smtp.gmail.com`, `587`) |
| `mail.usuario` · `mail.clave` | `LADONITA_MAIL_USUARIO` · `_CLAVE` | Cuenta que envía los correos. Con Gmail, una **contraseña de aplicación** (16 letras, sin espacios) |
| `mail.remitente` · `mail.nombre` | `LADONITA_MAIL_REMITENTE` · `_NOMBRE` | Remitente visible (por defecto el usuario y "La Doñita Gourmet") |
| `whatsapp.token` · `whatsapp.phone_id` | `LADONITA_WHATSAPP_TOKEN` · `_PHONE_ID` | API de WhatsApp Cloud (opcional) |
| `whatsapp.plantilla_cliente` · `whatsapp.plantilla_repartidor` | `LADONITA_WHATSAPP_PLANTILLA_CLIENTE` · `_REPARTIDOR` | Plantillas aprobadas en Meta (opcional) |
| — | `LADONITA_LOG_DIR` | Carpeta de logs |

La base del modo demo se crea sola en `~/ladonita-gourmet/demo`; si la borras, se vuelve a generar.

### Avisos por correo y WhatsApp

- **Correo al cliente:** se activa al configurar `LADONITA_MAIL_HOST` y `LADONITA_MAIL_USUARIO` (+ `LADONITA_MAIL_CLAVE`).
  Solo se envía si el cliente dejó su correo. Con Gmail: activa la verificación en 2 pasos de la cuenta del negocio y crea
  una *contraseña de aplicación* en *Cuenta de Google → Seguridad*.
- **WhatsApp automático:** requiere una cuenta de **WhatsApp Business Platform (API de WhatsApp Cloud de Meta)**: el
  *Phone number ID* y un *token de acceso permanente* del número del negocio. WhatsApp solo deja escribir texto libre a quien
  le habló al negocio en las últimas 24 horas; para escribir en cualquier momento (por ejemplo al repartidor) crea y aprueba
  en Meta dos plantillas de 4 variables y pon sus nombres en las variables de plantilla:
  - cliente: `{{1}}` nombre, `{{2}}` código de pedido, `{{3}}` estado ("Tu pedido fue confirmado"…), `{{4}}` enlace de seguimiento;
  - repartidor: `{{1}}` nombre, `{{2}}` código de pedido, `{{3}}` dirección, `{{4}}` enlace al pedido en el panel.
- **Sin WhatsApp automático** el sistema funciona igual: el detalle del pedido tiene los botones *Escribir al cliente* y
  *Avisar por WhatsApp a [repartidor]*, que abren WhatsApp con el mensaje y el enlace ya escritos.
- Cada envío queda en `auditoria.log` como `NOTIFICACION_ENVIADA` o `NOTIFICACION_FALLIDA` (sin guardar el correo ni el
  número completos). Los envíos van en segundo plano: si el correo o WhatsApp fallan, el pedido igual se registra.

---

## Despliegue en Render (Docker)

1. Render → *New → Web Service* → repositorio de GitHub → *Docker* (usa el `Dockerfile` de la raíz).
2. Variables: `LADONITA_DB_URL`, `LADONITA_DB_USER`, `LADONITA_DB_PASSWORD`, `LADONITA_APP_URL` (la URL pública de Render),
   `LADONITA_APP_WHATSAPP`, las de correo `LADONITA_MAIL_*` y, si se usa, `LADONITA_WHATSAPP_TOKEN` / `_PHONE_ID`.
   `LADONITA_DB_MODO=mysql` y `LADONITA_APP_COOKIE_SEGURA=true` ya vienen en el Dockerfile.
3. El Dockerfile compila el WAR con Maven y lo instala en Tomcat 10.1 como `ROOT.war`, con `RemoteIpValve` (IP real y HTTPS
   detrás del proxy de Render) y páginas de error sin versión del servidor.

---

## Estructura del repositorio

```
La-Donita-Gourmet/
├── BaseDatos/      Scripts SQL (01 esquema + carta · 02 actualización · 03 reportes · 04 datos de ejemplo)
├── JavaNetbeans/   Proyecto Maven (se abre en NetBeans): código Java, configuración y pom.xml
├── PaginaWeb/      Vistas JSP, estilos, JavaScript, imágenes (logo y fotos de la carta) y WEB-INF/web.xml
├── docs/           Manual de instalación y uso, preguntas frecuentes, diccionario de datos
├── Dockerfile      Imagen para Render (Maven → WAR → Tomcat 10.1)
├── EJECUTAR.bat    Arranque con doble clic (Windows)
└── .vscode/        Tareas para VS Code
```

El `pom.xml` de `JavaNetbeans` apunta a `../PaginaWeb` como carpeta web, así que al compilar se genera un solo `ladonita.war`.

El código Java está en `JavaNetbeans/src/main/java/com/ladonita/`, organizado en `controlador` (servlets), `modelo/entidades`,
`modelo/dao` (+ `impl` con JDBC), `filtro` (UTF-8, cabeceras de seguridad, CSRF, sesión) y `util` (incluye `Notificador`,
`Correo` y `WhatsApp`).

---

## Librerías externas

| Librería | Dónde se usa |
|---|---|
| **Google Guava** | `Cache` con expiración: bloqueo de 5 min tras 5 intentos de login (`AuthController`), límite de consultas de seguimiento por IP (`SeguimientoController`) y categorías del catálogo (`CacheCatalogo`). |
| **Apache POI** | `ExcelReporte`: exporta los reportes R01–R08 a Excel `.xlsx` con encabezados, formato de soles y totales con fórmula `SUM`. |
| **Apache Commons** | Lang y Validator en `Validador` (textos, números, correo); IO en las fotos de productos (`ProductoController`). |
| **Jakarta Mail (Eclipse Angus)** | `Correo`: correos HTML de confirmación al cliente por SMTP. |
| **Logback** (SLF4J) | `ladonita.log` (arranque y errores) y `auditoria.log` (quién hizo qué y avisos enviados), con rotación diaria y 30 días de historial (`logback.xml`, `Bitacora`). |

La API de WhatsApp Cloud se llama con `java.net.http.HttpClient` (incluido en Java 17), sin librerías extra.

## Seguridad
- Contraseñas con **PBKDF2-HMAC-SHA256** y sal aleatoria; mínimo 8 caracteres con letras y números.
- Consultas con **PreparedStatement**, token **CSRF** en los formularios y escape de salida contra **XSS**.
- Permisos por **rol**, filtro de sesión en `/admin/*`, bloqueo tras 5 intentos fallidos y sesión de 30 minutos. El regreso
  a una página después del login solo acepta rutas internas `/admin` (sin redirecciones a otros sitios).
- Cabeceras **Content-Security-Policy**, **Strict-Transport-Security** (con HTTPS), `X-Frame-Options`, `nosniff`,
  `Referrer-Policy` y `Permissions-Policy`; cookie de sesión `HttpOnly` + `SameSite=Lax` (+ `Secure` con HTTPS).
- Bootstrap desde CDN con **Subresource Integrity**; sin JavaScript en línea.
- Seguimiento limitado por sesión y por IP. Fotos validadas por tipo real (JPG/PNG/WEBP, máx. 2 MB). CSV protegido contra
  inyección de fórmulas.

## Notas
- Los códigos (`PED001`, `CLI001`…) son `VARCHAR(6)` y admiten hasta **999 registros por prefijo**.
- El stock se cuenta en **bocaditos**; "stock bajo" = 50 unidades o menos.
- El sistema necesita **internet** la primera vez (Maven descarga dependencias) y en los navegadores (Bootstrap y fuentes se
  cargan desde la red).
