package com.ladonita.modelo.entidades;

import com.google.common.base.Preconditions;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Carrito de compras guardado en la sesión del cliente.
 * Cada línea es un producto en una presentación (x 25, x 50, x 100 u). El stock se controla en
 * unidades (bocaditos): la suma de todas las líneas de un mismo producto no puede superarlo.
 */
public class Carrito implements Serializable {

    /** Máximo de presentaciones iguales por línea (evita pedidos absurdos por error de tipeo). */
    public static final int MAX_POR_LINEA = 200;

    private final Map<String, ItemCarrito> items = new LinkedHashMap<>();

    /**
     * Agrega presentaciones respetando el stock disponible.
     * @param presentacion presentación elegida, o null si el producto se vende por unidad
     * @return la cantidad final de esa línea (0 si no alcanzó el stock)
     */
    public int agregar(Producto p, Presentacion presentacion, int cantidad) {
        Preconditions.checkNotNull(p, "producto");
        Preconditions.checkNotNull(p.getIdProducto(), "el producto no tiene código");
        int unidades = presentacion == null ? 1 : presentacion.getUnidades();
        BigDecimal precio = presentacion == null ? p.getPrecio() : presentacion.getPrecio();
        String clave = ItemCarrito.clave(p.getIdProducto(), unidades);
        ItemCarrito item = items.get(clave);
        int nueva = (item == null ? 0 : item.getCantidad()) + cantidad;
        nueva = Math.min(nueva, Math.min(maximoPermitido(p, unidades, clave), MAX_POR_LINEA));
        if (nueva <= 0) {
            items.remove(clave);
            return 0;
        }
        items.put(clave, new ItemCarrito(p, unidades, precio, nueva));
        return nueva;
    }

    /** Cambia la cantidad de una línea (0 o menos la quita). Devuelve la cantidad final. */
    public int actualizar(Producto p, Presentacion presentacion, int cantidad) {
        int unidades = presentacion == null ? 1 : presentacion.getUnidades();
        items.remove(ItemCarrito.clave(p.getIdProducto(), unidades));
        return cantidad > 0 ? agregar(p, presentacion, cantidad) : 0;
    }

    /** Cuántas presentaciones de ese tamaño caben con el stock que dejan libre las otras líneas del producto. */
    private int maximoPermitido(Producto p, int unidades, String claveActual) {
        int ocupadas = items.values().stream()
                .filter(i -> i.getProducto().getIdProducto().equals(p.getIdProducto()) && !i.getClave().equals(claveActual))
                .mapToInt(ItemCarrito::getUnidadesTotales).sum();
        return Math.max(0, (p.getStock() - ocupadas) / unidades);
    }

    public void quitar(String clave) {
        items.remove(clave);
    }

    /** Quita todas las líneas de un producto (por ejemplo, si se desactivó). */
    public void quitarProducto(String idProducto) {
        items.values().removeIf(i -> i.getProducto().getIdProducto().equals(idProducto));
    }

    public ItemCarrito getItem(String clave) {
        return items.get(clave);
    }

    public void vaciar() {
        items.clear();
    }

    public List<ItemCarrito> getItems() {
        return new ArrayList<>(items.values());
    }

    public boolean isVacio() {
        return items.isEmpty();
    }

    /** Número de presentaciones (paquetes) en el carrito: es lo que muestra el globo del ícono. */
    public int getCantidadTotal() {
        return items.values().stream().mapToInt(ItemCarrito::getCantidad).sum();
    }

    /** Bocaditos en total. */
    public int getUnidadesTotales() {
        return items.values().stream().mapToInt(ItemCarrito::getUnidadesTotales).sum();
    }

    public BigDecimal getTotal() {
        return items.values().stream().map(ItemCarrito::getSubtotal).reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
