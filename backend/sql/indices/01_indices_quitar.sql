-- =====================================================================
-- 01_indices_quitar.sql  (PASO 1 de la comparación: estado "SIN índices")
-- Quita los 3 índices de optimización para medir las consultas "antes".
-- No toca las llaves primarias ni las restricciones UNIQUE.
-- Se puede ejecutar varias veces sin error.
-- =====================================================================
DROP INDEX IF EXISTS adopciones.idx_mascota_nombre_estado_raza;
DROP INDEX IF EXISTS ecommerce.idx_orden_usuario_fecha;
DROP INDEX IF EXISTS ecommerce.idx_producto_cate_precio;

-- Actualiza las estadísticas para que el planificador mida con datos al día
ANALYZE adopciones.mascota;
ANALYZE ecommerce.orden_compra;
ANALYZE ecommerce.producto;
