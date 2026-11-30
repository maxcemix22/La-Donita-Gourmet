package com.ladonita.util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeMultipart;
import java.io.UnsupportedEncodingException;
import java.util.Properties;

/**
 * Envío de correos por SMTP (Jakarta Mail / Eclipse Angus).
 * Configuración (db.properties o variables de entorno LADONITA_MAIL_*):
 * mail.host, mail.port (587), mail.usuario, mail.clave, mail.remitente, mail.nombre y mail.tls
 * (true por defecto: STARTTLS obligatorio; false solo para un servidor de pruebas local).
 * Con Gmail: host smtp.gmail.com, puerto 587 y una "contraseña de aplicación" (no la clave normal).
 * Si no hay mail.host / mail.usuario configurados, el sistema simplemente no envía correos.
 */
public final class Correo {

    private Correo() {
    }

    public static boolean configurado() {
        return !Config.get("mail.host", "").isBlank() && !Config.get("mail.usuario", "").isBlank();
    }

    /** Envía un correo con versión HTML y versión de texto plano. */
    public static void enviar(String destino, String asunto, String html, String texto)
            throws MessagingException, UnsupportedEncodingException {
        String usuario = Config.get("mail.usuario", "");
        String clave = Config.get("mail.clave", "");
        int puerto = Config.entero("mail.port", 587);

        Properties props = new Properties();
        props.put("mail.smtp.host", Config.get("mail.host", ""));
        props.put("mail.smtp.port", String.valueOf(puerto));
        props.put("mail.smtp.auth", "true");
        if (puerto == 465) {
            props.put("mail.smtp.ssl.enable", "true");
        } else if (Boolean.parseBoolean(Config.get("mail.tls", "true"))) {
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.starttls.required", "true");
        }
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "15000");
        props.put("mail.smtp.writetimeout", "15000");

        Session sesion = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(usuario, clave);
            }
        });

        MimeMessage m = new MimeMessage(sesion);
        m.setFrom(new InternetAddress(Config.get("mail.remitente", usuario),
                Config.get("mail.nombre", "La Doñita Gourmet"), "UTF-8"));
        m.setRecipients(Message.RecipientType.TO, InternetAddress.parse(destino, true));
        m.setSubject(asunto, "UTF-8");

        MimeBodyPart parteTexto = new MimeBodyPart();
        parteTexto.setText(texto, "UTF-8");
        MimeBodyPart parteHtml = new MimeBodyPart();
        parteHtml.setContent(html, "text/html; charset=UTF-8");
        MimeMultipart alternativa = new MimeMultipart("alternative");
        alternativa.addBodyPart(parteTexto);
        alternativa.addBodyPart(parteHtml);
        m.setContent(alternativa);

        Transport.send(m);
    }

    /** Escapa texto del usuario antes de ponerlo en el HTML del correo. */
    public static String html(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder b = new StringBuilder(s.length() + 16);
        for (char c : s.toCharArray()) {
            switch (c) {
                case '<' -> b.append("&lt;");
                case '>' -> b.append("&gt;");
                case '&' -> b.append("&amp;");
                case '"' -> b.append("&quot;");
                case '\'' -> b.append("&#39;");
                default -> b.append(c);
            }
        }
        return b.toString();
    }
}
