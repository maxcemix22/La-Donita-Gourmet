package com.ladonita.modelo.entidades;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Línea de un pedido. cantidad = número de presentaciones; unidadesPresentacion = bocaditos por
 * presentación (25, 50, 100; 1 = venta por unidad); precioUnitario = precio de la presentación.
 */
public class DetallePedido implements Serializable {

    private String idDetalle;
    private Producto producto;
    private int cantidad;
    private int unidadesPresentacion = 1;
    private BigDecimal precioUnitario;
    private BigDecimal subtotal;

    public DetallePedido() {
    }

    /** Venta por unidad al precio del producto. */
    public DetallePedido(Producto producto, int cantidad) {
        this(producto, 1, producto.getPrecio(), cantidad);
    }

    /** Venta por presentación: el precio debe venir de la BD, nunca del formulario. */
    public DetallePedido(Producto producto, int unidadesPresentacion, BigDecimal precioPresentacion, int cantidad) {
        this.producto = producto;
        this.cantidad = cantidad;
        this.unidadesPresentacion = unidadesPresentacion;
        this.precioUnitario = precioPresentacion;
        this.subtotal = precioPresentacion.multiply(BigDecimal.valueOf(cantidad));
    }

    public String getIdDetalle() { return idDetalle; }
    public void setIdDetalle(String idDetalle) { this.idDetalle = idDetalle; }
    public Producto getProducto() { return producto; }
    public void setProducto(Producto producto) { this.producto = producto; }
    public int getCantidad() { return cantidad; }
    public void setCantidad(int cantidad) { this.cantidad = cantidad; }
    public int getUnidadesPresentacion() { return unidadesPresentacion; }
    public void setUnidadesPresentacion(int unidadesPresentacion) { this.unidadesPresentacion = Math.max(1, unidadesPresentacion); }
    public BigDecimal getPrecioUnitario() { return precioUnitario; }
    public void setPrecioUnitario(BigDecimal precioUnitario) { this.precioUnitario = precioUnitario; }
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }

    public boolean isPorPresentacion() {
        return unidadesPresentacion > 1;
    }

    /** "x 25 u" o "unidad". */
    public String getPresentacionTexto() {
        return Presentacion.etiqueta(unidadesPresentacion);
    }

    /** Bocaditos de la línea (se descuentan del stock). */
    public int getUnidadesTotales() {
        return cantidad * unidadesPresentacion;
    }

    /** Descripción para mensajes: "2 × Causitas de Pollo (x 25 u)". */
    public String getDescripcion() {
        String nombre = producto == null ? "" : producto.getNombre();
        return cantidad + " × " + nombre + (isPorPresentacion() ? " (" + getPresentacionTexto() + ")" : "");
    }
}
