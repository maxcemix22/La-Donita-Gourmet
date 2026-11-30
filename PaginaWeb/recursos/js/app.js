// La Doñita Gourmet - comportamiento de la interfaz (solo mejora la experiencia;
// todas las reglas se validan otra vez en el servidor).
document.addEventListener("DOMContentLoaded", function () {

    // Checkout: muestra u oculta secciones según el tipo de pedido y el método de entrega.
    function alternar(nombre, valor, idSeccion) {
        var seccion = document.getElementById(idSeccion);
        if (!seccion) return;
        var actualizar = function () {
            var marcado = document.querySelector('input[name="' + nombre + '"]:checked');
            var visible = marcado && marcado.value === valor;
            seccion.classList.toggle("d-none", !visible);
            seccion.querySelectorAll("[data-requerido]").forEach(function (campo) {
                campo.required = visible;
            });
        };
        document.querySelectorAll('input[name="' + nombre + '"]').forEach(function (r) {
            r.addEventListener("change", actualizar);
        });
        actualizar();
    }
    alternar("tipo", "catering", "seccion-evento");
    alternar("tipo", "normal", "seccion-fecha-normal");
    alternar("metodoEntrega", "delivery", "seccion-delivery");

    // Checkout: la dirección de referencia ("1. Tus datos") completa sola la dirección del evento
    // (al elegir Catering) y la dirección de entrega (al elegir Delivery). En catering con delivery,
    // la entrega toma la dirección del evento. Si el cliente escribe en esos campos, ya no se tocan.
    var referencia = document.getElementById("direccion");
    var dirEvento = document.getElementById("direccionEvento");
    var dirEntrega = document.getElementById("direccionEntrega");
    if (referencia && (dirEvento || dirEntrega)) {
        var marcado = function (nombre) {
            var r = document.querySelector('input[name="' + nombre + '"]:checked');
            return r ? r.value : "";
        };
        var nota = function (campo, texto) {
            var n = document.getElementById("nota-" + campo.id);
            if (!n) return;
            n.textContent = texto ? "✓ Completada con " + texto + ". Puedes cambiarla." : "";
            n.classList.toggle("d-none", !texto);
        };
        var llenar = function (campo, valor, origen) {
            if (!campo) return;
            // Solo se llena si está vacío o si lo llenamos antes nosotros (no pisa lo que escribió el cliente).
            if (campo.value.trim() !== "" && campo.dataset.auto !== "1") return;
            campo.value = valor;
            campo.dataset.auto = valor ? "1" : "";
            nota(campo, valor ? origen : "");
            if (valor) campo.classList.remove("is-invalid");
        };
        var sincronizar = function () {
            var tipo = marcado("tipo");
            var ref = referencia.value.trim();
            if (tipo === "catering") {
                llenar(dirEvento, ref, "tu dirección de referencia");
            }
            if (marcado("metodoEntrega") === "delivery") {
                var evento = dirEvento ? dirEvento.value.trim() : "";
                if (tipo === "catering" && evento) {
                    llenar(dirEntrega, evento, "la dirección del evento");
                } else {
                    llenar(dirEntrega, ref, "tu dirección de referencia");
                }
            }
        };
        [dirEvento, dirEntrega].forEach(function (campo) {
            if (!campo) return;
            campo.addEventListener("input", function () {
                campo.dataset.auto = "";   // el cliente la escribió: se respeta
                nota(campo, "");
                if (campo === dirEvento) sincronizar();   // la entrega de catering sigue al evento
            });
        });
        referencia.addEventListener("input", sincronizar);
        document.querySelectorAll('input[name="tipo"], input[name="metodoEntrega"]').forEach(function (r) {
            r.addEventListener("change", sincronizar);
        });
        sincronizar();
    }

    // Imágenes: si una foto no carga se usa la de respaldo (data-respaldo). Reemplaza los onerror
    // en línea, que la política de seguridad de contenido (CSP) ya no permite.
    var usarRespaldo = function (img) {
        var respaldo = img.getAttribute("data-respaldo");
        if (respaldo && img.getAttribute("src") !== respaldo) {
            img.removeAttribute("data-respaldo");
            img.src = respaldo;
        }
    };
    document.addEventListener("error", function (e) {
        if (e.target && e.target.tagName === "IMG") usarRespaldo(e.target);
    }, true);
    document.querySelectorAll("img[data-respaldo]").forEach(function (img) {
        if (img.complete && img.naturalWidth === 0) usarRespaldo(img);
    });

    // Carta: al elegir la presentación (x 25 / x 50 / x 100 u) se muestra su precio en la tarjeta.
    document.querySelectorAll(".presentaciones input[type=radio]").forEach(function (radio) {
        radio.addEventListener("change", function () {
            var form = radio.form;
            var valor = form.querySelector("[data-precio-valor]");
            var etiqueta = form.querySelector("[data-precio-etiqueta]");
            if (valor) valor.textContent = "S/ " + radio.getAttribute("data-precio");
            if (etiqueta) etiqueta.textContent = "Precio " + radio.nextElementSibling.querySelector(".u").textContent;
        });
    });

    // Selectores que envían su formulario al cambiar (filtros de reportes).
    document.querySelectorAll("select[data-autoenviar]").forEach(function (sel) {
        sel.addEventListener("change", function () { sel.form.submit(); });
    });

    // Confirmación antes de acciones sensibles.
    document.querySelectorAll("form[data-confirmar]").forEach(function (form) {
        form.addEventListener("submit", function (e) {
            if (!confirm(form.getAttribute("data-confirmar"))) e.preventDefault();
        });
    });

    // Validación visual de Bootstrap.
    document.querySelectorAll("form.needs-validation").forEach(function (form) {
        form.addEventListener("submit", function (e) {
            if (!form.checkValidity()) {
                e.preventDefault();
                e.stopPropagation();
            }
            form.classList.add("was-validated");
        });
    });

    // Las alertas se cierran solas a los 6 segundos.
    document.querySelectorAll(".alert-auto").forEach(function (alerta) {
        setTimeout(function () {
            if (window.bootstrap) bootstrap.Alert.getOrCreateInstance(alerta).close();
        }, 6000);
    });
});

// ---------------- Panel interno ----------------
document.addEventListener("DOMContentLoaded", function () {
    // Menú lateral en celulares
    var sidebar = document.getElementById("sidebar");
    var fondo = document.getElementById("sidebarFondo");
    var abrir = document.getElementById("abrirMenu");
    function alternarMenu(abierto) {
        if (!sidebar) return;
        sidebar.classList.toggle("abierto", abierto);
        fondo.classList.toggle("visible", abierto);
    }
    if (abrir) abrir.addEventListener("click", function () { alternarMenu(true); });
    if (fondo) fondo.addEventListener("click", function () { alternarMenu(false); });

    // Fecha de hoy en la barra superior
    var fecha = document.getElementById("fechaHoy");
    if (fecha) {
        fecha.textContent = new Date().toLocaleDateString("es-PE", { weekday: "long", day: "numeric", month: "long" });
    }

    // Vista previa de la foto del producto antes de subirla
    var inputFoto = document.getElementById("foto");
    var preview = document.getElementById("fotoPreview");
    if (inputFoto && preview) {
        inputFoto.addEventListener("change", function () {
            var archivo = inputFoto.files && inputFoto.files[0];
            if (!archivo) return;
            if (archivo.size > 2 * 1024 * 1024) {
                alert("La foto supera los 2 MB. Elige una imagen más liviana.");
                inputFoto.value = "";
                return;
            }
            preview.src = URL.createObjectURL(archivo);
        });
    }

    // Formulario de usuario: muestra los datos laborales según el rol elegido
    var selectRol = document.getElementById("rol");
    if (selectRol) {
        var mostrarSeccion = function () {
            document.querySelectorAll("[data-rol]").forEach(function (sec) {
                var visible = sec.getAttribute("data-rol").split(" ").indexOf(selectRol.value) >= 0;
                sec.classList.toggle("d-none", !visible);
                sec.querySelectorAll("[data-requerido]").forEach(function (c) { c.required = visible; });
            });
        };
        selectRol.addEventListener("change", mostrarSeccion);
        mostrarSeccion();
    }

    // Botón imprimir (reportes)
    document.querySelectorAll("[data-imprimir]").forEach(function (b) {
        b.addEventListener("click", function () { window.print(); });
    });
});
