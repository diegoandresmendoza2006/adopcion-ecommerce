-- =====================================================================
-- 03_pruebas_explain.sql  (PASOS 2 y 4: medir)
-- Ejecuta ESTE archivo dos veces y toma captura de cada resultado:
--   PASO 2: después de 01_indices_quitar.sql  -> resultado "SIN índice"
--   PASO 4: después de 02_indices_crear.sql   -> resultado "CON índice"
-- En cada consulta fíjate en:
--   * el tipo de recorrido: "Seq Scan" (toda la tabla) o "Index Scan" / "Bitmap Index Scan" (usa índice)
--   * "Execution Time" (tiempo real, en milisegundos)
--   * "Buffers: shared hit/read" (páginas leídas)
-- (En pgAdmin/Neon: si EXPLAIN no muestra el detalle, ejecuta cada consulta por separado.)
-- =====================================================================

-- Q1. Buscar una mascota por nombre, estado y raza
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM adopciones.mascota
WHERE masc_nombre = 'Mascota42716'
  AND masc_estado_adopcion = 'En proceso'
  AND masc_raza_id = 6;

-- Q2. Las 10 órdenes más recientes de un usuario
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM ecommerce.orden_compra
WHERE orde_usua_id = 5
ORDER BY orde_fecha_compra DESC
LIMIT 10;

-- Q3. Productos de una categoría dentro de un rango de precio
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM ecommerce.producto
WHERE prod_cate_id = 2
  AND prod_precio BETWEEN 5000 AND 20000
ORDER BY prod_precio;

-- Nota: la búsqueda de usuario por correo ya usa índice desde el inicio,
-- porque usua_email tiene la restricción UNIQUE uq_usuario_email (crea su propio índice).
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM usuario.usuario WHERE usua_email = 'usuario4991@correo.com';
