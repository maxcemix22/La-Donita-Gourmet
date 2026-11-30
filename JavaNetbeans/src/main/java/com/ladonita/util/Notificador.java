package com.ladonita.util;

import com.ladonita.modelo.entidades.DetallePedido;
import com.ladonita.modelo.entidades.EstadoPedido;
import com.ladonita.modelo.entidades.Pedido;
import com.ladonita.modelo.entidades.Usuario;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Avisos automáticos del sistema (corrige DEF-01: "el cliente no recibe aviso al confirmar su pedido").
 * <ul>
 *   <li>Cliente: correo (si dejó su correo) y WhatsApp (si la API está configurada) cuando registra su
 *       pedido, cuando el negocio lo confirma (pasa a "En preparación"), cuando sale a reparto o está listo
 *       para recoger y cuando se entrega.</li>
 *   <li>Repartidor: WhatsApp con el enlace directo al pedido que se le asignó.</li>
 * </ul>
 * Los envíos se hacen en un hilo aparte: si el correo o WhatsApp fallan, el pedido igual queda
 * registrado y el error se anota en la bitácora (NOTIFICACION_FALLIDA) para revisarlo.
 */
public final class Notificador {

    private static final Logger LOG = LoggerFactory.getLogger(Notificador.class);
    private static final String VINO = "#7A1E21";

    private static final ExecutorService HILO = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "notificaciones");
        t.setDaemon(true);
        return t;
    });

    private Notificador() {
    }

    public static boolean whatsappAutomatico() {
        return WhatsApp.apiConfigurada();
    }

    public static boolean correoActivo() {
        return Correo.configurado();
    }

    /** Detiene el hilo de envíos al apagar la aplicación (espera hasta 10 s los envíos en curso). */
    public static void detener() {
        HILO.shutdown();
        try {
            if (!HILO.awaitTermination(10, TimeUnit.SECONDS)) {
                HILO.shutdownNow();
            }
        } catch (InterruptedException e) {
            HILO.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }

    // =====================================================================
    // Eventos
    // =====================================================================

    /** El cliente acaba de registrar su pedido. Devuelve true si se programó al menos un aviso. */
    public static boolean pedidoRegistrado(Pedido p) {
        return avisarCliente(p, EstadoPedido.PENDIENTE);
    }

    /** El personal cambió el estado del pedido. Devuelve true si se programó al menos un aviso al cliente. */
    public static boolean estadoActualizado(Pedido p, EstadoPedido nuevo) {
        if (nuevo == EstadoPedido.PENDIENTE) {
            return false; // corrección interna del administrador: no se avisa
        }
        return avisarCliente(p, nuevo);
    }

    /**
     * Se asignó un repartidor. Envía el WhatsApp automático si la API está configurada.
     * @return true si se programó el envío automático; false si el personal debe usar el enlace wa.me
     */
    public static boolean repartidorAsignado(Pedido p, Usuario repartidor) {
        if (!whatsappAutomatico() || WhatsApp.numeroInternacional(repartidor.getTelefono()) == null) {
            return false;
        }
        String texto = mensajeRepartidor(p, repartidor);
        List<String> parametros = List.of(repartidor.getNombres(), p.getIdPedido(),
                p.getDireccionEntrega() == null ? "Por coordinar" : p.getDireccionEntrega(), enlacePanel(p));
        HILO.submit(() -> enviarWhatsApp(repartidor.getTelefono(), texto,
                Config.get("whatsapp.plantilla_repartidor", ""), parametros, p.getIdPedido(), "repartidor"));
        return true;
    }

    private static boolean avisarCliente(Pedido p, EstadoPedido estado) {
        boolean programado = false;
        String correo = p.getCliente() == null ? null : p.getCliente().getCorreo();
        if (correoActivo() && correo != null && !correo.isBlank()) {
            String asunto = asuntoCorreo(p, estado);
            String html = htmlCorreo(p, estado);
            String texto = mensajeCliente(p, estado);
            HILO.submit(() -> enviarCorreo(correo, asunto, html, texto, p.getIdPedido(), estado));
            programado = true;
        }
        String telefono = p.getCliente() == null ? null : p.getCliente().getTelefono();
        if (whatsappAutomatico() && WhatsApp.numeroInternacional(telefono) != null) {
            String texto = mensajeCliente(p, estado);
            List<String> parametros = List.of(p.getCliente().getNombres(), p.getIdPedido(), titulo(p, estado), enlaceSeguimiento(p));
            HILO.submit(() -> enviarWhatsApp(telefono, texto, Config.get("whatsapp.plantilla_cliente", ""),
                    parametros, p.getIdPedido(), "cliente/" + estado.getValorBD()));
            programado = true;
        }
        return programado;
    }

    private static void enviarCorreo(String destino, String asunto, String html, String texto, String idPedido, EstadoPedido estado) {
        try {
            Correo.enviar(destino, asunto, html, texto);
            Bitacora.info(null, "NOTIFICACION_ENVIADA", "correo pedido=" + idPedido + " evento=" + estado.getValorBD()
                    + " destino=" + ocultarCorreo(destino));
        } catch (Exception e) {
            LOG.error("No se pudo enviar el correo del pedido {}: {}", idPedido, e.getMessage());
            Bitacora.alerta(null, "NOTIFICACION_FALLIDA", "correo pedido=" + idPedido + " evento=" + estado.getValorBD()
                    + " causa=" + e.getClass().getSimpleName());
        }
    }

    private static void enviarWhatsApp(String telefono, String texto, String plantilla, List<String> parametros,
                                       String idPedido, String evento) {
        try {
            WhatsApp.enviarApi(telefono, texto, plantilla, parametros);
            Bitacora.info(null, "NOTIFICACION_ENVIADA", "whatsapp pedido=" + idPedido + " evento=" + evento
                    + " destino=" + ocultarTelefono(telefono));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } catch (Exception e) {
            LOG.error("No se pudo enviar el WhatsApp del pedido {}: {}", idPedido, e.getMessage());
            Bitacora.alerta(null, "NOTIFICACION_FALLIDA", "whatsapp pedido=" + idPedido + " evento=" + evento
                    + " causa=" + e.getClass().getSimpleName());
        }
    }

    // =====================================================================
    // Textos (también se usan en los enlaces wa.me del panel)
    // =====================================================================

    public static String enlaceSeguimiento(Pedido p) {
        return Config.appUrl() + "/seguimiento?codigo=" + p.getIdPedido();
    }

    public static String enlacePanel(Pedido p) {
        return Config.appUrl() + "/admin/pedidos/detalle?id=" + p.getIdPedido();
    }

    /** Mensaje para el repartidor: qué pedido es, a dónde va y el enlace directo al pedido en el panel. */
    public static String mensajeRepartidor(Pedido p, Usuario repartidor) {
        StringBuilder m = new StringBuilder();
        m.append("Hola ").append(repartidor.getNombres()).append(", La Doñita Gourmet te asignó el pedido *")
                .append(p.getIdPedido()).append("* para delivery.\n\n");
        m.append("📍 Dirección: ").append(p.getDireccionEntrega() == null ? "Por coordinar" : p.getDireccionEntrega()).append('\n');
        m.append("🕒 Entrega estimada: ").append(p.getFechaEntregaTexto()).append('\n');
        if (p.getCliente() != null) {
            m.append("👤 Cliente: ").append(p.getCliente().getNombreCompleto()).append(" · ").append(p.getCliente().getTelefono()).append('\n');
        }
        m.append("💵 Total: S/ ").append(p.getTotal()).append("\n\n");
        m.append("Revisa el detalle y actualiza el estado aquí:\n").append(enlacePanel(p));
        return m.toString();
    }

    /** Mensaje para el cliente según el estado de su pedido. */
    public static String mensajeCliente(Pedido p, EstadoPedido estado) {
        String nombre = p.getCliente() == null ? "" : p.getCliente().getNombres();
        StringBuilder m = new StringBuilder();
        m.append("¡Hola ").append(nombre).append("! ").append(cuerpo(p, estado)).append("\n\n");
        if (estado == EstadoPedido.PENDIENTE || estado == EstadoPedido.EN_PREPARACION) {
            for (DetallePedido d : p.getDetalles()) {
                m.append("• ").append(d.getDescripcion()).append(" — S/ ").append(d.getSubtotal()).append('\n');
            }
            m.append("Total: S/ ").append(p.getTotal()).append("\n\n");
        }
        m.append("Sigue tu pedido con el código ").append(p.getIdPedido()).append(" y tu celular: ")
                .append(enlaceSeguimiento(p)).append("\n\n");
        m.append("La Doñita Gourmet · WhatsApp ").append(WhatsApp.numeroVisible());
        return m.toString();
    }

    private static String titulo(Pedido p, EstadoPedido estado) {
        return switch (estado) {
            case PENDIENTE -> "Recibimos tu pedido";
            case EN_PREPARACION -> "Tu pedido fue confirmado";
            case EN_CAMINO -> p.isDelivery() ? "Tu pedido va en camino" : "Tu pedido está listo para recoger";
            case ENTREGADO -> "Tu pedido fue entregado";
        };
    }

    private static String cuerpo(Pedido p, EstadoPedido estado) {
        String id = p.getIdPedido();
        return switch (estado) {
            case PENDIENTE -> "Recibimos tu pedido " + id + " en La Doñita Gourmet. Te avisaremos apenas lo confirmemos.";
            case EN_PREPARACION -> "Tu pedido " + id + " fue confirmado y ya lo estamos preparando. Entrega estimada: "
                    + p.getFechaEntregaTexto() + ".";
            case EN_CAMINO -> p.isDelivery()
                    ? "Tu pedido " + id + " va en camino" + (p.getRepartidor() != null
                        ? " con " + p.getRepartidor().getNombres() : "") + " a " + p.getDireccionEntrega() + "."
                    : "Tu pedido " + id + " está listo para recoger en nuestro local.";
            case ENTREGADO -> "Tu pedido " + id + " fue entregado. ¡Gracias por elegir La Doñita Gourmet!";
        };
    }

    private static String asuntoCorreo(Pedido p, EstadoPedido estado) {
        return titulo(p, estado) + " · " + p.getIdPedido() + " · La Doñita Gourmet";
    }

    private static String htmlCorreo(Pedido p, EstadoPedido estado) {
        StringBuilder h = new StringBuilder();
        h.append("<!DOCTYPE html><html lang=\"es\"><body style=\"margin:0;background:#F6EFDF;font-family:Arial,Helvetica,sans-serif;color:#2b1a17\">");
        h.append("<table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\"><tr><td align=\"center\" style=\"padding:24px 12px\">");
        h.append("<table role=\"presentation\" width=\"560\" cellpadding=\"0\" cellspacing=\"0\" style=\"max-width:560px;background:#ffffff;border:1px solid #e6dccb;border-radius:14px\">");
        h.append("<tr><td align=\"center\" style=\"padding:28px 24px 8px\"><img src=\"").append(Correo.html(Config.appUrl()))
                .append("/recursos/img/logo-correo.png\" width=\"180\" alt=\"La Doñita Gourmet\" style=\"display:block;border:0\"></td></tr>");
        h.append("<tr><td style=\"padding:8px 28px 0\"><h1 style=\"font-family:Georgia,serif;color:").append(VINO)
                .append(";font-size:24px;margin:12px 0\">").append(Correo.html(titulo(p, estado))).append("</h1>");
        h.append("<p style=\"font-size:15px;line-height:1.6;margin:0 0 16px\">¡Hola ")
                .append(Correo.html(p.getCliente().getNombres())).append("! ").append(Correo.html(cuerpo(p, estado))).append("</p>");
        h.append("<p style=\"font-size:13px;color:#5b4540;margin:0 0 6px\">Código de pedido</p>");
        h.append("<p style=\"font-family:Georgia,serif;font-size:28px;letter-spacing:3px;color:").append(VINO)
                .append(";font-weight:bold;margin:0 0 18px\">").append(Correo.html(p.getIdPedido())).append("</p>");
        if (!p.getDetalles().isEmpty()) {
            h.append("<table role=\"presentation\" width=\"100%\" cellpadding=\"6\" cellspacing=\"0\" style=\"font-size:14px;border-top:1px solid #e6dccb\">");
            for (DetallePedido d : p.getDetalles()) {
                h.append("<tr><td style=\"border-bottom:1px solid #f0e8da\">").append(Correo.html(d.getDescripcion()))
                        .append("</td><td align=\"right\" style=\"border-bottom:1px solid #f0e8da;white-space:nowrap\">S/ ")
                        .append(d.getSubtotal()).append("</td></tr>");
            }
            h.append("<tr><td style=\"font-weight:bold\">Total</td><td align=\"right\" style=\"font-weight:bold;white-space:nowrap\">S/ ")
                    .append(p.getTotal()).append("</td></tr></table>");
        }
        h.append("<p style=\"font-size:14px;line-height:1.6;margin:16px 0\"><strong>Entrega:</strong> ")
                .append(Correo.html(p.getMetodoEntrega().getEtiqueta()));
        if (p.isDelivery() && p.getDireccionEntrega() != null) {
            h.append(" · ").append(Correo.html(p.getDireccionEntrega()));
        }
        h.append("<br><strong>Fecha estimada:</strong> ").append(Correo.html(p.getFechaEntregaTexto()));
        if (p.isCatering() && p.getEvento() != null) {
            h.append("<br><strong>Evento:</strong> ").append(Correo.html(p.getEvento().getTipoServicio())).append(" · ")
                    .append(Correo.html(p.getEvento().getPersonasTexto())).append(" · ")
                    .append(Correo.html(p.getEvento().getFechaEventoTexto()));
        }
        h.append("</p>");
        h.append("<p style=\"text-align:center;margin:24px 0\"><a href=\"").append(Correo.html(enlaceSeguimiento(p)))
                .append("\" style=\"background:").append(VINO)
                .append(";color:#ffffff;text-decoration:none;padding:12px 26px;border-radius:999px;font-weight:bold;display:inline-block\">Seguir mi pedido</a></p>");
        h.append("<p style=\"font-size:12px;color:#5b4540;line-height:1.6;margin:0 0 24px\">¿Dudas o cambios? Escríbenos por WhatsApp al ")
                .append(Correo.html(WhatsApp.numeroVisible()))
                .append(" o al correo ladonitagourmet8@gmail.com. El pago se coordina al confirmar el pedido.</p>");
        h.append("</td></tr></table>");
        h.append("<p style=\"font-size:11px;color:#8a7a70;margin:14px 0 0\">La Doñita Gourmet · Experiencias culinarias a medida · Lima, Perú</p>");
        h.append("</td></tr></table></body></html>");
        return h.toString();
    }

    private static String ocultarCorreo(String correo) {
        int at = correo.indexOf('@');
        return at <= 1 ? "***" : correo.charAt(0) + "***" + correo.substring(at);
    }

    private static String ocultarTelefono(String telefono) {
        String n = telefono == null ? "" : telefono.replaceAll("\\D", "");
        return n.length() <= 3 ? "***" : "******" + n.substring(n.length() - 3);
    }
}
