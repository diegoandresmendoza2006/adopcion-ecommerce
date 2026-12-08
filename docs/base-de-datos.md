# Base de datos — Paws&Shop

Motor: PostgreSQL · Esquemas: `adopciones`, `ecommerce`, `usuario` · 17 tablas de negocio + 16 tablas de auditoría `aud_*`

Scripts (en `backend/sql/`): `03_Script_Base_Datos.sql` (crea todo desde cero), `01_extension_app.sql`
(se aplica sobre el respaldo `04_Respaldo.backup`) e `indices/` (índices de optimización, aparte para comparar).
La documentación completa y el modelo relacional en PDF se entregan en el proyecto de Bases de Datos II.

![Diagrama entidad-relación](erd.png)

## Resumen
- **adopciones:** refugio, especie, raza, mascota, solicitud_adopcion, seguimiento_adopcion, favorito_mascota
- **ecommerce:** categoria_producto, producto, seleccion_producto (carrito/favoritos), metodo_pago, orden_compra, detalle_orden, pago
- **usuario:** role, usuario, notificacion, y la vista `v_auditoria` (une las 16 tablas `aud_*`)

## Reglas dentro de la base de datos
- **CHECK:** estados válidos, precios/stock/cantidades no negativos.
- **Funciones:** `fn_calcular_total_orden`, `fn_total_mascotas_refugio`, `fn_total_mascotas_registradas`.
- **Procedimientos con COMMIT/ROLLBACK:** `ecommerce.sp_registrar_compra`, `ecommerce.sp_cancelar_orden`,
  `adopciones.sp_resolver_solicitud`. El backend los llama con `CALL` en una conexión autocommit (`app/procedimientos.py`).
- **Triggers:** 16 de auditoría (`trg_aud_*`), total de la orden, y notificaciones de solicitudes y pedidos.
- **Índices:** no vienen creados; se crean con `backend/sql/indices/02_indices_crear.sql` (`idx_mascota_nombre_estado_raza`, `idx_producto_cate_precio`, `idx_orden_usuario_fecha`).

## Pruebas
`pytest` usa SQLite por defecto. Con `TEST_DATABASE_URL` apuntando a una base de PRUEBAS (restaurada del respaldo
+ `01_extension_app.sql`) también prueba los procedimientos y triggers reales. **Nunca** apuntes esa variable a producción:
cada prueba vacía las tablas.
