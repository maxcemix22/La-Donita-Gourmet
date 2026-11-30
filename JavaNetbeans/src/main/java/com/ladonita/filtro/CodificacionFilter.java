package com.ladonita.filtro;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Fuerza UTF-8 (tildes y ñ) y agrega cabeceras de seguridad a todas las respuestas.
 * HZ-03: Content-Security-Policy (solo scripts propios y de cdn.jsdelivr.net, sin JavaScript en línea)
 * y Strict-Transport-Security cuando la petición llega por HTTPS (en Render, vía X-Forwarded-Proto).
 */
public class CodificacionFilter implements Filter {

    private static final String CSP = String.join("; ",
            "default-src 'self'",
            "script-src 'self' https://cdn.jsdelivr.net",
            "style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://fonts.googleapis.com",
            "font-src 'self' data: https://cdn.jsdelivr.net https://fonts.gstatic.com",
            "img-src 'self' data: https:",
            "connect-src 'self'",
            "object-src 'none'",
            "base-uri 'self'",
            "form-action 'self'",
            "frame-ancestors 'none'");

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        HttpServletResponse r = (HttpServletResponse) resp;
        r.setHeader("X-Content-Type-Options", "nosniff");
        r.setHeader("X-Frame-Options", "DENY");
        r.setHeader("Referrer-Policy", "same-origin");
        r.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=(), payment=()");
        r.setHeader("Content-Security-Policy", CSP);
        if (req.isSecure()) {
            r.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
        }
        // HZ-05: no revelar el servidor ni su versión (Jetty la agrega al iniciar la respuesta;
        // Tomcat 10.1 no la envía por defecto).
        r.setHeader("Server", "La Donita Gourmet");
        chain.doFilter(req, resp);
    }
}
