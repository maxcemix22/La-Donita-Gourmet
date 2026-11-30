package com.ladonita.modelo.entidades;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Presentación de venta de un producto de la carta: cuántas unidades (bocaditos) trae
 * y cuánto cuesta. La carta Nov–Dic 2026 vende cada bocadito en x 25, x 50 y x 100 unidades.
 */
public class Presentacion implements Serializable {

    private int unidades;
    private BigDecimal precio;

    public Presentacion() {
    }

    public Presentacion(int unidades, BigDecimal precio) {
        this.unidades = unidades;
        this.precio = precio;
    }

    public int getUnidades() { return unidades; }
    public void setUnidades(int unidades) { this.unidades = unidades; }
    public BigDecimal getPrecio() { return precio; }
    public void setPrecio(BigDecimal precio) { this.precio = precio; }

    /** Texto como en la carta: "x 25 u". */
    public String getEtiqueta() {
        return etiqueta(unidades);
    }

    public static String etiqueta(int unidades) {
        return unidades > 1 ? "x " + unidades + " u" : "unidad";
    }
}
