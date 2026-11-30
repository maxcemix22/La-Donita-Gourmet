package com.ladonita.controlador;

import com.google.common.cache.Cache;
import com.google.common.cache.CacheBuilder;
import com.ladonita.modelo.dao.impl.PedidoDAOImpl;
import com.ladonita.modelo.entidades.Pedido;
import com.ladonita.util.Bitacora;
import com.ladonita.util.Validador;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.concurrent.TimeUnit;

/**
 * Seguimiento público: el cliente consulta el estado de su pedido con el código y su teléfono
 * (ambos deben coincidir, así nadie ve pedidos ajenos solo probando códigos).
 * Límite de consultas por sesión y también por IP (HZ-02: con una cookie nueva se podía seguir probando).
 */
@WebServlet(name = "SeguimientoController", urlPatterns = {"/seguimiento"})
public class SeguimientoController extends ControladorBase {

    private static final int MAX_CONSULTAS = 15;
    /** Consultas permitidas por IP en 10 minutos (varias personas pueden compartir la IP de una red). */
    private static final int MAX_POR_IP = 30;

    /** Consultas por IP (Guava Cache): cada consulta renueva la expiración, como el bloqueo del login. */
    private final Cache<String, Integer> consultasPorIp = CacheBuilder.newBuilder()
            .expireAfterWrite(10, TimeUnit.MINUTES)
            .maximumSize(50_000)
            .build();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Enlace de los correos/WhatsApp: /seguimiento?codigo=PED017 deja el código escrito.
        String codigo = req.getParameter("codigo");
        if (codigo != null && Validador.id(codigo.trim().toUpperCase())) {
            req.setAttribute("codigo", codigo.trim().toUpperCase());
        }
        vista(req, resp, "seguimiento");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String codigo = Validador.limpiar(req.getParameter("codigo"));
        codigo = codigo == null ? null : codigo.toUpperCase();
        String telefono = Validador.limpiar(req.getParameter("telefono"));
        req.setAttribute("codigo", codigo);

        HttpSession sesion = req.getSession();
        Integer consultas = (Integer) sesion.getAttribute("consultasSeguimiento");
        consultas = consultas == null ? 1 : consultas + 1;
        sesion.setAttribute("consultasSeguimiento", consultas);
        int porIp = consultasPorIp.asMap().merge(req.getRemoteAddr(), 1, Integer::sum);
        if (consultas > MAX_CONSULTAS || porIp > MAX_POR_IP) {
            if (porIp == MAX_POR_IP + 1) {
                Bitacora.alerta(req, "SEGUIMIENTO_LIMITE_IP", "consultas=" + porIp);
            }
            req.setAttribute("error", "Hiciste demasiadas consultas. Inténtalo más tarde o escríbenos por WhatsApp.");
            vista(req, resp, "seguimiento");
            return;
        }

        Pedido p = null;
        if (Validador.id(codigo) && Validador.telefono(telefono)) {
            final String id = codigo;
            p = bd(cn -> new PedidoDAOImpl(cn).buscarPorId(id));
            if (p != null && !p.getCliente().getTelefono().equals(telefono)) {
                p = null;
            }
        }
        if (p == null) {
            req.setAttribute("error", "No encontramos un pedido con ese código y teléfono. Revisa los datos.");
        } else {
            req.setAttribute("pedido", p);
        }
        vista(req, resp, "seguimiento");
    }
}
