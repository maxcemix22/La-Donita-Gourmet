package com.ladonita.modelo.entidades;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class Producto implements Serializable {

    private String idProducto;
    private Categoria categoria;
    private String nombre;
    private String descripcion;
    /** Precio de referencia por unidad (bocadito). Se usa tal cual si el producto no tiene presentaciones. */
    private BigDecimal precio;
    /** Stock en unidades (bocaditos). */
    private int stock;
    private boolean estado;
    private String fotoUrl;
    /** Presentaciones de venta de la carta (x 25, x 50, x 100 unidades), ordenadas de menor a mayor. */
    private List<Presentacion> presentaciones = new ArrayList<>();

    /**
     * Umbral de stock bajo en unidades (la BD no tiene columna de stock mínimo; igual que el reporte R04).
     * 50 bocaditos = menos de dos presentaciones de 25.
     */
    public static final int STOCK_MINIMO = 50;

    public Producto() {
    }

    public String getFotoUrl() { return fotoUrl; }
    public void setFotoUrl(String fotoUrl) { this.fotoUrl = fotoUrl; }

    /** true si la foto es una URL https externa (se usa tal cual, sin anteponer el contexto). */
    public boolean isFotoExterna() {
        return fotoUrl != null && fotoUrl.startsWith("https://");
    }

    /** Ruta de la foto: URL externa, foto subida (imagenes/...) o la foto de su categoría. */
    public String getFotoRuta() {
        if (fotoUrl != null && !fotoUrl.isBlank()) {
            return fotoUrl;
        }
        return getFotoCategoria();
    }

    /** Imagen de la categoría: se usa cuando el producto no tiene foto propia. */
    public String getFotoCategoria() {
        String cat = categoria == null || categoria.getIdCategoria() == null ? "CAT001" : categoria.getIdCategoria();
        return "recursos/img/categorias/" + cat + ".jpg";
    }

    public boolean isStockBajo() {
        return stock <= STOCK_MINIMO;
    }

    // ---------------- Presentaciones ----------------

    public List<Presentacion> getPresentaciones() { return presentaciones; }

    public void setPresentaciones(List<Presentacion> presentaciones) {
        List<Presentacion> lista = new ArrayList<>(presentaciones == null ? List.of() : presentaciones);
        lista.sort(Comparator.comparingInt(Presentacion::getUnidades));
        this.presentaciones = lista;
    }

    /** true si se vende por presentaciones (x25, x50...) y no por unidad suelta. */
    public boolean isConPresentaciones() {
        return !presentaciones.isEmpty();
    }

    /** Presentación con esas unidades, o null si el producto no la ofrece. */
    public Presentacion getPresentacion(int unidades) {
        for (Presentacion p : presentaciones) {
            if (p.getUnidades() == unidades) {
                return p;
            }
        }
        return null;
    }

    /** Presentación más pequeña (la que se muestra seleccionada por defecto). */
    public Presentacion getPresentacionBase() {
        return presentaciones.isEmpty() ? null : presentaciones.get(0);
    }

    /** Precio más bajo con el que se puede comprar el producto ("desde S/ ..."). */
    public BigDecimal getPrecioDesde() {
        return presentaciones.isEmpty() ? precio : presentaciones.get(0).getPrecio();
    }

    /** Unidades mínimas que se pueden pedir (para saber si hay stock suficiente). */
    public int getUnidadesMinimas() {
        return presentaciones.isEmpty() ? 1 : presentaciones.get(0).getUnidades();
    }

    public String getIdProducto() { return idProducto; }
    public void setIdProducto(String idProducto) { this.idProducto = idProducto; }
    public Categoria getCategoria() { return categoria; }
    public void setCategoria(Categoria categoria) { this.categoria = categoria; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public BigDecimal getPrecio() { return precio; }
    public void setPrecio(BigDecimal precio) { this.precio = precio; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public boolean isEstado() { return estado; }
    public void setEstado(boolean estado) { this.estado = estado; }

    /** Activo y con stock suficiente para al menos la presentación más pequeña. */
    public boolean isDisponible() {
        return estado && stock >= getUnidadesMinimas();
    }
}
