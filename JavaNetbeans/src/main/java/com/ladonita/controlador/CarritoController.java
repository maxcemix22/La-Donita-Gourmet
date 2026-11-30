package com.ladonita.controlador;

import com.ladonita.modelo.dao.ProductoDAO;
import com.ladonita.modelo.dao.impl.ProductoDAOImpl;
import com.ladonita.modelo.entidades.Carrito;
import com.ladonita.modelo.entidades.ItemCarrito;
import com.ladonita.modelo.entidades.Presentacion;
import com.ladonita.modelo.entidades.Producto;
import com.ladonita.util.Conexion;
import com.ladonita.util.Validador;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Carrito de compras del cliente, guardado en la sesión.
 * Cada línea es un producto en una presentación de la carta (x 25, x 50 o x 100 unidades).
 */
@WebServlet(name = "CarritoController", urlPatterns = {"/carrito"})
public class CarritoController extends ControladorBase {

    /** Clave de línea: código de producto + unidades de la presentación (PRO001-25). */
    private static final Pattern CLAVE = Pattern.compile("^([A-Z]{3}\\d{3})-(\\d{1,4})$");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        verCarrito(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String accion = req.getParameter("accion");
        Carrito carrito = obtenerCarrito(req);

        if ("vaciar".equals(accion)) {
            carrito.vaciar();
            flash(req, "info", "Tu carrito quedó vacío.");
            redirigir(req, resp, "/carrito");
            return;
        }
        switch (accion == null ? "" : accion) {
            case "agregar" -> agregar(req, resp, carrito);
            case "actualizar" -> actualizar(req, resp, carrito);
            case "quitar" -> {
                String clave = req.getParameter("clave");
                if (clave != null && CLAVE.matcher(clave).matches()) {
                    carrito.quitar(clave);
                    flash(req, "info", "Producto retirado del carrito.");
                }
                redirigir(req, resp, "/carrito");
            }
            default -> redirigir(req, resp, "/carrito");
        }
    }

    private void verCarrito(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("carrito", obtenerCarrito(req));
        vista(req, resp, "carrito");
    }

    private void agregar(HttpServletRequest req, HttpServletResponse resp, Carrito carrito)
            throws ServletException, IOException {
        String idProducto = req.getParameter("idProducto");
        int cantidad = Math.max(1, Validador.entero(req.getParameter("cantidad"), 1));
        Producto p = Validador.id(idProducto) ? buscarProducto(idProducto) : null;
        Presentacion presentacion = p == null ? null : elegirPresentacion(p, req.getParameter("unidades"));

        if (p == null || !p.isDisponible() || (p.isConPresentaciones() && presentacion == null)) {
            flash(req, "warning", "Ese producto no está disponible por ahora.");
        } else {
            int unidades = presentacion == null ? 1 : presentacion.getUnidades();
            ItemCarrito previo = carrito.getItem(ItemCarrito.clave(idProducto, unidades));
            int antes = previo == null ? 0 : previo.getCantidad();
            int ahora = carrito.agregar(p, presentacion, cantidad);
            String nombre = p.getNombre() + (presentacion == null ? "" : " (" + presentacion.getEtiqueta() + ")");
            if (ahora - antes < cantidad) {
                flash(req, "warning", "Solo quedan " + p.getStock() + " unidades de " + p.getNombre()
                        + ". Ajustamos la cantidad en tu carrito.");
            } else {
                flash(req, "success", nombre + " se agregó a tu carrito.");
            }
        }
        // Regresa a la categoría que el cliente estaba viendo.
        String categoria = req.getParameter("categoria");
        redirigir(req, resp, Validador.id(categoria) ? "/catalogo?categoria=" + categoria + "#catalogo" : "/catalogo#catalogo");
    }

    private void actualizar(HttpServletRequest req, HttpServletResponse resp, Carrito carrito)
            throws ServletException, IOException {
        String clave = req.getParameter("clave");
        Matcher m = clave == null ? null : CLAVE.matcher(clave);
        if (m == null || !m.matches()) {
            redirigir(req, resp, "/carrito");
            return;
        }
        int cantidad = Validador.entero(req.getParameter("cantidad"), -1);
        Producto p = buscarProducto(m.group(1));
        Presentacion presentacion = p == null ? null : elegirPresentacion(p, m.group(2));
        boolean valida = p != null && p.isDisponible() && (presentacion != null || !p.isConPresentaciones());
        if (!valida || cantidad <= 0) {
            carrito.quitar(clave);
            flash(req, "info", "Producto retirado del carrito.");
        } else {
            int ahora = carrito.actualizar(p, presentacion, cantidad);
            if (ahora < cantidad) {
                flash(req, "warning", "Solo quedan " + p.getStock() + " unidades de " + p.getNombre() + ".");
            }
        }
        redirigir(req, resp, "/carrito");
    }

    /**
     * Presentación pedida por el cliente, validada contra las del producto en la BD.
     * Si el producto no tiene presentaciones (venta por unidad) devuelve null.
     */
    private Presentacion elegirPresentacion(Producto p, String unidadesTexto) {
        if (!p.isConPresentaciones()) {
            return null;
        }
        int unidades = Validador.entero(unidadesTexto, p.getPresentacionBase().getUnidades());
        return p.getPresentacion(unidades);
    }

    private Producto buscarProducto(String id) throws ServletException {
        try (Connection cn = Conexion.getConexion()) {
            ProductoDAO dao = new ProductoDAOImpl(cn);
            return dao.buscarPorId(id);
        } catch (SQLException e) {
            throw new ServletException("No se pudo conectar a la base de datos", e);
        }
    }
}
