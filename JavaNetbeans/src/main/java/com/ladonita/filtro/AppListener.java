package com.ladonita.filtro;

import com.ladonita.util.Config;
import com.ladonita.util.Notificador;
import com.ladonita.util.WhatsApp;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/** Al arrancar, deja en la aplicación los datos de configuración que usan todas las vistas. */
@WebListener
public class AppListener implements ServletContextListener {

    private static final Logger LOG = LoggerFactory.getLogger(AppListener.class);

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        // HZ-04: cookie de sesión con Secure cuando la app corre con HTTPS (SameSite=Lax va en web.xml).
        ctx.getSessionCookieConfig().setSecure(Config.cookieSegura());
        ctx.setAttribute("modoDemo", Config.modoDemo());
        ctx.setAttribute("whatsappNumero", Config.whatsapp());
        ctx.setAttribute("whatsappVisible", WhatsApp.numeroVisible());
        ctx.setAttribute("whatsappContacto", WhatsApp.enlace("¡Hola La Doñita Gourmet! Quisiera hacer una consulta."));
        ctx.setAttribute("whatsappCotizacion", WhatsApp.enlace("¡Hola La Doñita Gourmet! Quisiera una cotización para mi evento.\n"
                + "• Número de invitados: \n• Fecha: \n• Hora: \n• Lugar: "));
        ctx.setAttribute("whatsappPostres", WhatsApp.enlace("¡Hola La Doñita Gourmet! Quisiera cotizar una torta o postre a medida."));
        LOG.info("La Doñita Gourmet iniciada en modo {} | WhatsApp {} | fotos en {}",
                Config.modoDemo() ? "DEMO (H2 embebida)" : "MySQL", WhatsApp.numeroVisible(), Config.carpetaImagenes());
        LOG.info("Notificaciones: correo {} | WhatsApp automático {} | enlaces con {}",
                Notificador.correoActivo() ? "ACTIVO" : "no configurado",
                Notificador.whatsappAutomatico() ? "ACTIVO (API de WhatsApp Cloud)" : "no configurado (se usan enlaces wa.me)",
                Config.appUrl());
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        Notificador.detener();
    }
}
