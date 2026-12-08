-- =====================================================================
-- 02_indices_crear.sql  (PASO 3 de la comparación: estado "CON índices")
-- Crea los 3 índices compuestos de optimización.
-- Se puede ejecutar varias veces sin error.
-- =====================================================================

-- Q1: buscar mascotas por nombre + estado de adopción + raza
CREATE INDEX IF NOT EXISTS idx_mascota_nombre_estado_raza
    ON adopciones.mascota USING btree (masc_nombre, masc_estado_adopcion, masc_raza_id);

-- Q2: órdenes de un usuario, de la más reciente a la más antigua
CREATE INDEX IF NOT EXISTS idx_orden_usuario_fecha
    ON ecommerce.orden_compra USING btree (orde_usua_id, orde_fecha_compra DESC);

-- Q3: productos por categoría y rango de precio
CREATE INDEX IF NOT EXISTS idx_producto_cate_precio
    ON ecommerce.producto USING btree (prod_cate_id, prod_precio);

ANALYZE adopciones.mascota;
ANALYZE ecommerce.orden_compra;
ANALYZE ecommerce.producto;

-- Verificación: debe listar los 3 índices
SELECT schemaname, tablename, indexname
FROM pg_indexes
WHERE indexname IN ('idx_mascota_nombre_estado_raza','idx_orden_usuario_fecha','idx_producto_cate_precio')
ORDER BY indexname;
