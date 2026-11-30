<%@ include file="fragmentos/init.jspf" %>
<c:set var="titulo" value="Carta de Bocaditos y Catering"/><c:set var="seccion" value="catalogo"/>
<%@ include file="fragmentos/cabecera.jspf" %>

<!-- 1. Portada -->
<section class="hero">
    <div class="container contenedor">
        <div class="row g-5 align-items-center">
            <div class="col-lg-6">
                <img class="logo-hero" src="${ctx}/recursos/img/logo.png" alt="La Doñita Gourmet" width="340" height="160">
                <div class="pastilla-lugar mb-3">
                    <span class="punto"></span>
                    <span class="eyebrow" style="color: var(--ld-cacao)">Carta de Bocaditos · Noviembre – Diciembre 2026</span>
                </div>
                <h1 class="mb-3">Experiencias culinarias <em>a medida</em></h1>
                <p class="lead mb-4">Un servicio de catering artesanal diseñado para elevar cada celebración. Cuidamos cada detalle estético
                    y culinario para ofrecer una mesa inolvidable.</p>
                <div class="d-flex flex-wrap gap-3 mb-4">
                    <a href="#catalogo" class="btn btn-ld"><i class="bi bi-journal-richtext me-1"></i> Ver la carta</a>
                    <a href="#eventos" class="btn btn-suave"><i class="bi bi-balloon-heart me-1"></i> Cotizar mi evento</a>
                </div>
                <div class="row g-3 confianza" style="max-width: 34rem">
                    <div class="col-4 d-flex align-items-center gap-2"><i class="bi bi-boxes"></i> Por 25, 50 o 100 unidades</div>
                    <div class="col-4 d-flex align-items-center gap-2"><i class="bi bi-patch-check"></i> Salados y dulces artesanales</div>
                    <div class="col-4 d-flex align-items-center gap-2"><i class="bi bi-scooter"></i> Delivery en Lima</div>
                </div>
            </div>
            <div class="col-lg-6">
                <div class="collage">
                    <div class="marco-carta"><img src="${ctx}/recursos/img/categorias/CAT001.jpg" alt="Box de bocaditos salados surtidos" loading="eager"></div>
                    <div class="marco-carta"><img src="${ctx}/recursos/img/productos/PRO033.jpg" alt="Tequeños crocantes" loading="lazy"></div>
                    <div class="marco-carta"><img src="${ctx}/recursos/img/productos/PRO042.jpg" alt="Minitartaletas de fresa" loading="lazy"></div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- 2. Carta -->
<section class="seccion pt-4" id="catalogo">
    <div class="container contenedor">
        <div class="text-center mx-auto mb-4" style="max-width: 46rem">
            <span class="eyebrow">Bocaditos salados y dulces</span>
            <h2 class="titulo-seccion mt-2">Nuestra Carta</h2>
            <p class="text-muted fs-6">Elige tus bocaditos y la presentación (x 25, x 50 o x 100 unidades), agrégalos al carrito y confirma tu pedido en minutos.</p>
        </div>

        <div class="barra-filtros d-flex flex-column flex-lg-row align-items-lg-center justify-content-between gap-3 mb-4">
            <div class="d-flex gap-2 overflow-auto pb-1 pb-lg-0">
                <a href="${ctx}/catalogo#catalogo" class="chip-categoria ${empty categoriaActual ? 'activa' : ''}"><i class="bi bi-grid"></i> Toda la carta</a>
                <c:forEach var="cat" items="${categorias}">
                    <a href="${ctx}/catalogo?categoria=${cat.idCategoria}#catalogo"
                       class="chip-categoria ${cat.idCategoria == categoriaActual ? 'activa' : ''}"><c:out value="${cat.nombre}"/></a>
                </c:forEach>
            </div>
            <form class="buscador-ld" method="get" action="${ctx}/catalogo#catalogo" role="search">
                <c:if test="${not empty categoriaActual}"><input type="hidden" name="categoria" value="${categoriaActual}"></c:if>
                <i class="bi bi-search"></i>
                <input type="search" name="q" class="form-control" maxlength="60" placeholder="Buscar bocadito..."
                       value="<c:out value='${busqueda}'/>" aria-label="Buscar bocaditos">
            </form>
        </div>

        <c:choose>
            <c:when test="${empty productos}">
                <div class="panel estado-vacio">
                    <i class="bi bi-search-heart"></i>
                    <h4 class="mt-3">No encontramos bocaditos</h4>
                    <p>Prueba con otra búsqueda o revisa toda la carta.</p>
                    <a href="${ctx}/catalogo#catalogo" class="btn btn-ld">Ver toda la carta</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-4">
                    <c:forEach var="p" items="${productos}">
                        <div class="col">
                            <article class="card-producto">
                                <div class="foto">
                                    <img src="${p.fotoExterna ? '' : ctx.concat('/')}${p.fotoRuta}" loading="lazy" alt="<c:out value='${p.nombre}'/>"
                                         data-respaldo="${ctx}/${p.fotoCategoria}">
                                    <div class="etiquetas">
                                        <c:choose>
                                            <c:when test="${not p.disponible}"><span class="etiqueta gris">AGOTADO</span></c:when>
                                            <c:when test="${p.stockBajo}"><span class="etiqueta alerta">¡ÚLTIMAS ${p.stock} UNIDADES!</span></c:when>
                                        </c:choose>
                                        <span class="etiqueta"><c:out value="${p.categoria.nombre}"/></span>
                                    </div>
                                </div>
                                <h3><c:out value="${p.nombre}"/></h3>
                                <p class="descripcion"><c:out value="${p.descripcion}"/></p>
                                <form method="post" action="${ctx}/carrito">
                                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                    <input type="hidden" name="accion" value="agregar">
                                    <input type="hidden" name="idProducto" value="${p.idProducto}">
                                    <input type="hidden" name="categoria" value="${categoriaActual}">
                                    <c:if test="${p.conPresentaciones}">
                                        <fieldset class="presentaciones" ${p.disponible ? '' : 'disabled'}>
                                            <legend>Presentación</legend>
                                            <c:forEach var="pr" items="${p.presentaciones}" varStatus="st">
                                                <div class="opcion">
                                                    <input type="radio" name="unidades" value="${pr.unidades}" id="pres-${p.idProducto}-${pr.unidades}"
                                                           data-precio="<fmt:formatNumber value='${pr.precio}' minFractionDigits='2' maxFractionDigits='2'/>"
                                                           ${st.first ? 'checked' : ''} ${pr.unidades > p.stock ? 'disabled' : ''}>
                                                    <label for="pres-${p.idProducto}-${pr.unidades}">
                                                        <span class="u">${pr.etiqueta}</span>
                                                        <span class="p">S/ <fmt:formatNumber value="${pr.precio}" maxFractionDigits="2"/></span>
                                                    </label>
                                                </div>
                                            </c:forEach>
                                        </fieldset>
                                    </c:if>
                                    <div class="pie-card">
                                        <div>
                                            <c:choose>
                                                <c:when test="${p.conPresentaciones}">
                                                    <span class="precio-label" data-precio-etiqueta>Desde</span>
                                                    <span class="precio" data-precio-valor aria-live="polite">S/ <fmt:formatNumber value="${p.precioDesde}" minFractionDigits="2" maxFractionDigits="2"/></span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="precio-label">Precio</span>
                                                    <span class="precio">S/ <fmt:formatNumber value="${p.precio}" minFractionDigits="2" maxFractionDigits="2"/> <small>c/u</small></span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="d-flex align-items-center gap-2">
                                            <input type="number" name="cantidad" value="1" min="1" max="${p.conPresentaciones ? 200 : p.stock}"
                                                   class="form-control form-control-sm input-cantidad"
                                                   aria-label="Cantidad${p.conPresentaciones ? ' de presentaciones' : ''}" ${p.disponible ? '' : 'disabled'}>
                                            <button type="submit" class="btn btn-ld btn-sm" ${p.disponible ? '' : 'disabled'}>
                                                <i class="bi bi-cart-plus"></i> Agregar
                                            </button>
                                        </div>
                                    </div>
                                </form>
                            </article>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<!-- 3. Postres a medida -->
<section class="seccion pt-0" id="postres">
    <div class="container contenedor">
        <div class="tarjeta-carta">
            <div class="row g-4 align-items-center">
                <div class="col-md-5">
                    <img class="foto-postre" src="${ctx}/recursos/img/productos/PRO042.jpg" alt="Minitartaletas decoradas" loading="lazy">
                </div>
                <div class="col-md-7">
                    <span class="eyebrow">Tortas y postres premium</span>
                    <h2 class="titulo-seccion mt-2">Postres a Medida</h2>
                    <p class="text-muted fs-6">Más allá de nuestros bocaditos, creamos experiencias dulces personalizadas. Comunícate con nosotros
                        para recibir tu cotización a medida para tortas y postres premium.</p>
                    <a class="btn btn-whatsapp" href="<c:out value='${applicationScope.whatsappPostres}'/>" target="_blank" rel="noopener">
                        <i class="bi bi-whatsapp"></i> Cotizar mi postre</a>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- 4. Diseñemos tu evento (banda oscura) -->
<section class="seccion seccion-oscura" id="eventos">
    <div class="container contenedor">
        <div class="text-center mx-auto mb-5" style="max-width: 44rem">
            <span class="eyebrow">Catering para eventos</span>
            <h2 class="titulo-seccion mt-2 text-white">Diseñemos tu evento</h2>
            <p>Para preparar tu cotización y brindarte una experiencia personalizada, cuéntanos:</p>
        </div>
        <div class="row g-3 mb-4">
            <div class="col-6 col-lg-3"><div class="dato-evento"><i class="bi bi-people"></i><h3>Número de invitados</h3><p>¿Cuántas personas asistirán?</p></div></div>
            <div class="col-6 col-lg-3"><div class="dato-evento"><i class="bi bi-calendar-event"></i><h3>Fecha</h3><p>¿Qué día es tu evento?</p></div></div>
            <div class="col-6 col-lg-3"><div class="dato-evento"><i class="bi bi-clock"></i><h3>Hora</h3><p>¿A qué hora empieza?</p></div></div>
            <div class="col-6 col-lg-3"><div class="dato-evento"><i class="bi bi-geo-alt"></i><h3>Lugar</h3><p>¿Dónde se realizará?</p></div></div>
        </div>
        <div class="d-flex flex-wrap justify-content-center gap-3">
            <a class="btn btn-whatsapp" href="<c:out value='${applicationScope.whatsappCotizacion}'/>" target="_blank" rel="noopener">
                <i class="bi bi-whatsapp"></i> Pedir mi cotización</a>
            <a href="#catalogo" class="btn btn-light rounded-pill fw-semibold px-4" style="color: var(--ld-cacao)">
                Armar mi pedido de catering <i class="bi bi-arrow-right"></i></a>
        </div>
        <p class="text-center small mt-3 mb-0" style="color: #f1dede">Al confirmar tu pedido elige «Catering / evento» y completa los datos del evento.</p>
    </div>
</section>

<!-- 5. Cómo funciona -->
<section class="seccion">
    <div class="container contenedor">
        <div class="text-center mx-auto mb-5" style="max-width: 40rem">
            <span class="eyebrow">Proceso fácil &amp; rápido</span>
            <h2 class="titulo-seccion mt-2">¿Cómo funciona tu pedido?</h2>
            <p class="text-muted">Pide tus bocaditos en 3 simples pasos.</p>
        </div>
        <div class="row g-4">
            <div class="col-md-4"><div class="paso"><span class="numero">1</span><div class="icono"><i class="bi bi-basket2"></i></div>
                <h5>Elige tus bocaditos</h5><p>Escoge en la carta y selecciona la presentación: x 25, x 50 o x 100 unidades.</p></div></div>
            <div class="col-md-4"><div class="paso"><span class="numero">2</span><div class="icono"><i class="bi bi-clipboard-check"></i></div>
                <h5>Confirma tu pedido</h5><p>Déjanos tus datos, elige delivery o recojo y, si es un evento, cuéntanos los detalles.</p></div></div>
            <div class="col-md-4"><div class="paso"><span class="numero">3</span><div class="icono"><i class="bi bi-envelope-check"></i></div>
                <h5>Recibe la confirmación</h5><p>Te avisamos por correo o WhatsApp cuando confirmemos tu pedido y cuando salga a reparto.</p></div></div>
        </div>
        <div class="text-center mt-4">
            <a href="#catalogo" class="btn btn-ld px-4">Comenzar mi pedido ahora <i class="bi bi-arrow-right"></i></a>
        </div>
    </div>
</section>

<%@ include file="fragmentos/pie.jspf" %>
