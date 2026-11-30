package com.ladonita.modelo.entidades;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Línea del carrito de compras (vive en la sesión, no en la BD): un producto en una presentación
 * (x 25, x 50, x 100 unidades; 1 = por unidad) y cuántas de esas presentaciones se piden.
 */
public class ItemCarrito implements Serializable {

    private final Producto producto;
    private final int unidadesPresentacion;
    private final BigDecimal precioPresentacion;
    private int cantidad;

    public ItemCarrito(Producto producto, int unidadesPresentacion, BigDecimal precioPresentacion, int cantidad) {
        this.producto = producto;
        this.unidadesPresentacion = unidadesPresentacion;
        this.precioPresentacion = precioPresentacion;
        this.cantidad = cantidad;
    }

    /** Clave única de la línea: producto + presentación (ej. PRO001-25). */
    public static String clave(String idProducto, int unidades) {
        return idProducto + "-" + unidades;
    }

    public String getClave() { return clave(producto.getIdProducto(), unidadesPresentacion); }
    public Producto getProducto() { return producto; }
    public int getUnidadesPresentacion() { return unidadesPresentacion; }
    public BigDecimal getPrecioPresentacion() { return precioPresentacion; }
    public int getCantidad() { return cantidad; }
    public void setCantidad(int cantidad) { this.cantidad = cantidad; }

    /** "x 25 u" o "unidad". */
    public String getPresentacionTexto() {
        return Presentacion.etiqueta(unidadesPresentacion);
    }

    public boolean isPorPresentacion() {
        return unidadesPresentacion > 1;
    }

    /** Bocaditos que suma la línea (lo que se descuenta del stock). */
    public int getUnidadesTotales() {
        return cantidad * unidadesPresentacion;
    }

    public BigDecimal getSubtotal() {
        return precioPresentacion.multiply(BigDecimal.valueOf(cantidad));
    }
}
