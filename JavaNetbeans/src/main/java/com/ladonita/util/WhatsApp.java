package com.ladonita.util;

import com.ladonita.modelo.entidades.DetallePedido;
import com.ladonita.modelo.entidades.Pedido;
import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;

/**
 * WhatsApp del negocio.
 * <ul>
 *   <li>Enlaces wa.me (click-to-chat): siempre disponibles, abren WhatsApp con el mensaje escrito.</li>
 *   <li>Envío automático con la API oficial de WhatsApp Cloud (Meta): solo si están configurados
 *       {@code whatsapp.token} y {@code whatsapp.phone_id} (variables LADONITA_WHATSAPP_TOKEN y
 *       LADONITA_WHATSAPP_PHONE_ID). Sin esa configuración el sistema usa los enlaces wa.me.</li>
 * </ul>
 */
public final class WhatsApp {

    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();

    private WhatsApp() {
    }

    // =====================================================================
    // Enlaces wa.me
    // =====================================================================

    /** Resumen del pedido que el cliente envía al negocio desde la confirmación. */
    public static String enlacePedido(Pedido p) {
        StringBuilder m = new StringBuilder();
        m.append("¡Hola La Doñita Gourmet! Acabo de registrar mi pedido *").append(p.getIdPedido()).append("*\n\n");
        for (DetallePedido d : p.getDetalles()) {
            m.append("• ").append(d.getDescripcion()).append(" — S/ ").append(d.getSubtotal()).append('\n');
        }
        m.append("\n*Total: S/ ").append(p.getTotal()).append("*\n");
        m.append("Tipo: ").append(p.getTipo().getEtiqueta()).append(" | Entrega: ").append(p.getMetodoEntrega().getEtiqueta()).append('\n');
        if (p.isDelivery() && p.getDireccionEntrega() != null) {
            m.append("Dirección: ").append(p.getDireccionEntrega()).append('\n');
        }
        if (p.isCatering() && p.getEvento() != null) {
            m.append("Evento: ").append(p.getEvento().getTipoServicio()).append(", ")
                    .append(p.getEvento().getPersonasTexto()).append(", ")
                    .append(p.getEvento().getFechaEventoTexto()).append('\n');
        }
        m.append("A nombre de: ").append(p.getCliente().getNombreCompleto());
        return enlace(m.toString());
    }

    /** Enlace para escribirle al negocio. */
    public static String enlace(String mensaje) {
        return "https://wa.me/" + Config.whatsapp() + "?text=" + codificar(mensaje);
    }

    /** Enlace para escribirle a cualquier número (cliente o repartidor) con el mensaje ya escrito. */
    public static String enlaceA(String telefono, String mensaje) {
        String numero = numeroInternacional(telefono);
        return numero == null ? null : "https://wa.me/" + numero + "?text=" + codificar(mensaje);
    }

    private static String codificar(String texto) {
        return URLEncoder.encode(texto, StandardCharsets.UTF_8).replace("+", "%20");
    }

    /**
     * Número con código de país para WhatsApp. Los celulares peruanos de 9 dígitos (9XXXXXXXX)
     * reciben el prefijo 51; si ya trae código de país se deja igual. Devuelve null si no es válido.
     */
    public static String numeroInternacional(String telefono) {
        if (telefono == null) {
            return null;
        }
        String n = telefono.replaceAll("\\D", "");
        if (n.length() == 9 && n.startsWith("9")) {
            return "51" + n;
        }
        return n.length() >= 10 && n.length() <= 15 ? n : null;
    }

    /** Número con formato legible para mostrar (ej. +51 937 227 925). */
    public static String numeroVisible() {
        return visible(Config.whatsapp());
    }

    public static String visible(String numero) {
        String n = numero == null ? "" : numero.replaceAll("\\D", "");
        if (n.length() == 11 && n.startsWith("51")) {
            return "+51 " + n.substring(2, 5) + " " + n.substring(5, 8) + " " + n.substring(8);
        }
        return "+" + n;
    }

    // =====================================================================
    // API de WhatsApp Cloud (envío automático)
    // =====================================================================

    /** true si hay token e identificador del número configurados. */
    public static boolean apiConfigurada() {
        return !Config.get("whatsapp.token", "").isBlank() && !Config.get("whatsapp.phone_id", "").isBlank();
    }

    /**
     * Envía un mensaje por la API de WhatsApp Cloud. Si hay una plantilla aprobada configurada se usa
     * (obligatorio para escribir a alguien que no le habló al negocio en las últimas 24 h); si no, va
     * como texto libre.
     *
     * @param plantilla  nombre de la plantilla aprobada en Meta, o vacío para texto libre
     * @param parametros valores de {{1}}, {{2}}... del cuerpo de la plantilla
     * @throws IOException si la API responde con error o no se pudo conectar
     */
    public static void enviarApi(String telefono, String texto, String plantilla, List<String> parametros)
            throws IOException, InterruptedException {
        String numero = numeroInternacional(telefono);
        if (numero == null) {
            throw new IOException("Número de WhatsApp no válido");
        }
        String cuerpo;
        if (plantilla != null && !plantilla.isBlank()) {
            StringBuilder ps = new StringBuilder();
            for (String p : parametros) {
                if (ps.length() > 0) {
                    ps.append(',');
                }
                ps.append("{\"type\":\"text\",\"text\":").append(json(p)).append('}');
            }
            cuerpo = "{\"messaging_product\":\"whatsapp\",\"to\":" + json(numero) + ",\"type\":\"template\","
                    + "\"template\":{\"name\":" + json(plantilla) + ",\"language\":{\"code\":"
                    + json(Config.get("whatsapp.idioma", "es")) + "},"
                    + "\"components\":[{\"type\":\"body\",\"parameters\":[" + ps + "]}]}}";
        } else {
            cuerpo = "{\"messaging_product\":\"whatsapp\",\"to\":" + json(numero) + ",\"type\":\"text\","
                    + "\"text\":{\"preview_url\":true,\"body\":" + json(texto) + "}}";
        }
        // whatsapp.api_base solo se cambia para pruebas (simulador local de la API).
        String url = Config.get("whatsapp.api_base", "https://graph.facebook.com") + "/"
                + Config.get("whatsapp.api_version", "v23.0") + "/" + Config.get("whatsapp.phone_id", "") + "/messages";
        HttpRequest req = HttpRequest.newBuilder(URI.create(url))
                .timeout(Duration.ofSeconds(15))
                .header("Authorization", "Bearer " + Config.get("whatsapp.token", ""))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(cuerpo, StandardCharsets.UTF_8))
                .build();
        HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (resp.statusCode() / 100 != 2) {
            String detalle = resp.body() == null ? "" : resp.body();
            throw new IOException("La API de WhatsApp respondió " + resp.statusCode() + ": "
                    + detalle.substring(0, Math.min(300, detalle.length())));
        }
    }

    /** Cadena JSON con comillas y caracteres escapados. */
    static String json(String s) {
        StringBuilder b = new StringBuilder("\"");
        for (char c : (s == null ? "" : s).toCharArray()) {
            switch (c) {
                case '"' -> b.append("\\\"");
                case '\\' -> b.append("\\\\");
                case '\n' -> b.append("\\n");
                case '\r' -> b.append("\\r");
                case '\t' -> b.append("\\t");
                default -> {
                    if (c < 0x20) {
                        b.append(String.format("\\u%04x", (int) c));
                    } else {
                        b.append(c);
                    }
                }
            }
        }
        return b.append('"').toString();
    }
}
