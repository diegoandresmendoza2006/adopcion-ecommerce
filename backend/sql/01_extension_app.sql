-- =====================================================================
-- Paws&Shop - 01_extension_app.sql
-- Se ejecuta UNA vez sobre la base restaurada (adopcion_ecommerce.backup).
-- Es idempotente: se puede volver a correr sin romper nada.
-- NO crea ni quita los 3 indices de optimizacion (estan en indices/*.sql).
-- Contenido:
--   1. Columnas nuevas que la app necesita
--   2. Tabla favorito_mascota
--   3. Defaults, UNIQUE (email+rol) y CHECK
--   4. Triggers de negocio (total de la orden y notificaciones)
--   5. Procedimientos almacenados con COMMIT / ROLLBACK
--   6. Vista de auditoria
--   7. Usuarios de demostracion con contrasena conocida
-- =====================================================================
SET search_path = public;

-- ---------- 1. COLUMNAS NUEVAS ----------
ALTER TABLE adopciones.refugio
  ADD COLUMN IF NOT EXISTS refu_latitud  double precision,
  ADD COLUMN IF NOT EXISTS refu_longitud double precision;

ALTER TABLE usuario.usuario
  ADD COLUMN IF NOT EXISTS usua_fecha_nacimiento date,
  ADD COLUMN IF NOT EXISTS usua_telefono         varchar(30),
  ADD COLUMN IF NOT EXISTS usua_direccion        varchar(255),
  ADD COLUMN IF NOT EXISTS usua_tipo_documento   varchar(5),
  ADD COLUMN IF NOT EXISTS usua_numero_documento varchar(20),
  ADD COLUMN IF NOT EXISTS usua_foto_url         text;

ALTER TABLE adopciones.mascota
  ADD COLUMN IF NOT EXISTS masc_imagen_url text;

ALTER TABLE ecommerce.producto
  ADD COLUMN IF NOT EXISTS prod_imagen_url text;

ALTER TABLE adopciones.solicitud_adopcion
  ADD COLUMN IF NOT EXISTS soli_nombre_contacto           varchar(150),
  ADD COLUMN IF NOT EXISTS soli_fecha_nacimiento          date,
  ADD COLUMN IF NOT EXISTS soli_telefono                  varchar(30),
  ADD COLUMN IF NOT EXISTS soli_email_contacto            varchar(100),
  ADD COLUMN IF NOT EXISTS soli_direccion                 varchar(255),
  ADD COLUMN IF NOT EXISTS soli_tipo_vivienda             varchar(50),
  ADD COLUMN IF NOT EXISTS soli_vivienda_permite_mascotas boolean,
  ADD COLUMN IF NOT EXISTS soli_tiene_patio               boolean,
  ADD COLUMN IF NOT EXISTS soli_tiene_cercas              boolean,
  ADD COLUMN IF NOT EXISTS soli_personas_hogar            integer,
  ADD COLUMN IF NOT EXISTS soli_tuvo_mascotas             boolean,
  ADD COLUMN IF NOT EXISTS soli_mascotas_vacunadas        boolean,
  ADD COLUMN IF NOT EXISTS soli_mascotas_esterilizadas    boolean,
  ADD COLUMN IF NOT EXISTS soli_horas_solo                integer,
  ADD COLUMN IF NOT EXISTS soli_responsable_viajes        text,
  ADD COLUMN IF NOT EXISTS soli_motivo                    text,
  ADD COLUMN IF NOT EXISTS soli_comentario_encargado      text,
  ADD COLUMN IF NOT EXISTS soli_fecha_respuesta           timestamp,
  ADD COLUMN IF NOT EXISTS soli_resuelto_por_id           integer;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_solicitud_resuelto_por') THEN
    ALTER TABLE adopciones.solicitud_adopcion
      ADD CONSTRAINT fk_solicitud_resuelto_por
      FOREIGN KEY (soli_resuelto_por_id) REFERENCES usuario.usuario (usua_id) ON DELETE SET NULL;
  END IF;
END $$;

-- ---------- 2. FAVORITOS DE MASCOTAS ----------
CREATE TABLE IF NOT EXISTS adopciones.favorito_mascota (
  favo_usua_id integer   NOT NULL REFERENCES usuario.usuario (usua_id)  ON DELETE CASCADE,
  favo_masc_id integer   NOT NULL REFERENCES adopciones.mascota (masc_id) ON DELETE CASCADE,
  favo_fecha   timestamp NOT NULL DEFAULT now(),
  CONSTRAINT pk_favorito_mascota PRIMARY KEY (favo_usua_id, favo_masc_id)
);

-- ---------- 3. DEFAULTS, UNIQUE Y CHECK ----------
ALTER TABLE usuario.usuario                  ALTER COLUMN usua_fecha_registro    SET DEFAULT now();
ALTER TABLE adopciones.solicitud_adopcion    ALTER COLUMN soli_fecha_solicitud   SET DEFAULT now();
ALTER TABLE adopciones.seguimiento_adopcion  ALTER COLUMN segu_fecha_reporte     SET DEFAULT now();
ALTER TABLE ecommerce.orden_compra           ALTER COLUMN orde_fecha_compra      SET DEFAULT now();
ALTER TABLE ecommerce.pago                   ALTER COLUMN pago_fecha_pago        SET DEFAULT now();
ALTER TABLE usuario.notificacion             ALTER COLUMN noti_fecha_creacion    SET DEFAULT now();
ALTER TABLE usuario.notificacion             ALTER COLUMN noti_leida             SET DEFAULT false;

-- La app permite registrar un refugio sin direccion o telefono todavia
ALTER TABLE adopciones.refugio ALTER COLUMN refu_direccion DROP NOT NULL;
ALTER TABLE adopciones.refugio ALTER COLUMN refu_telefono  DROP NOT NULL;

-- Una misma persona puede tener cuenta de Usuario y de Encargado con el mismo correo
ALTER TABLE usuario.usuario DROP CONSTRAINT IF EXISTS uq_usuario_email;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'uq_usuario_email_rol') THEN
    ALTER TABLE usuario.usuario ADD CONSTRAINT uq_usuario_email_rol UNIQUE (usua_email, usua_role_id);
  END IF;
END $$;

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT * FROM (VALUES
    ('ecommerce.producto',            'ck_producto_precio',   'prod_precio >= 0'),
    ('ecommerce.producto',            'ck_producto_stock',    'prod_stock >= 0'),
    ('ecommerce.detalle_orden',       'ck_detalle_cantidad',  'deta_cantidad > 0'),
    ('ecommerce.detalle_orden',       'ck_detalle_precio',    'deta_precio_unitario >= 0'),
    ('ecommerce.orden_compra',        'ck_orden_total',       'orde_total >= 0'),
    ('ecommerce.orden_compra',        'ck_orden_estado',      $q$orde_estado_pendiente IN ('Pendiente','Pagada','Enviada','Entregada','Cancelada')$q$),
    ('ecommerce.pago',                'ck_pago_monto',        'pago_monto >= 0'),
    ('ecommerce.seleccion_producto',  'ck_seleccion_cantidad','sele_cantidad > 0'),
    ('ecommerce.seleccion_producto',  'ck_seleccion_tipo',    $q$sele_tipo_lista IN ('Carrito','Favoritos')$q$),
    ('adopciones.mascota',            'ck_mascota_edad',      'masc_edad_en_meses >= 0'),
    ('adopciones.mascota',            'ck_mascota_estado',    $q$masc_estado_adopcion IN ('Disponible','En proceso','Adoptado')$q$),
    ('adopciones.solicitud_adopcion', 'ck_solicitud_estado',  $q$soli_estado IN ('Pendiente','Aprobada','Rechazada')$q$)
  ) AS t(tabla, nombre, regla)
  LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = r.nombre) THEN
      EXECUTE format('ALTER TABLE %s ADD CONSTRAINT %I CHECK (%s)', r.tabla, r.nombre, r.regla);
    END IF;
  END LOOP;
END $$;

-- ---------- 4. TRIGGERS DE NEGOCIO ----------
-- 4.1 Mantiene orde_total = suma de los detalles (usa fn_calcular_total_orden)
CREATE OR REPLACE FUNCTION ecommerce.fn_actualizar_total_orden() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE v_orde_id integer;
BEGIN
  v_orde_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.deta_orde_id ELSE NEW.deta_orde_id END;
  UPDATE ecommerce.orden_compra
     SET orde_total = usuario.fn_calcular_total_orden(v_orde_id)
   WHERE orde_id = v_orde_id;
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS trg_detalle_actualiza_total ON ecommerce.detalle_orden;
CREATE TRIGGER trg_detalle_actualiza_total
AFTER INSERT OR UPDATE OR DELETE ON ecommerce.detalle_orden
FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_actualizar_total_orden();

-- 4.2 Notificacion al usuario cuando se crea o cambia su solicitud de adopcion
CREATE OR REPLACE FUNCTION adopciones.fn_notificar_solicitud() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE v_mascota varchar(100);
BEGIN
  SELECT masc_nombre INTO v_mascota FROM adopciones.mascota WHERE masc_id = NEW.soli_masc_id;
  IF TG_OP = 'INSERT' THEN
    INSERT INTO usuario.notificacion (noti_usua_id, noti_titulo, noti_mensaje)
    VALUES (NEW.soli_usua_id, 'Solicitud recibida',
            'Recibimos tu solicitud de adopcion para ' || COALESCE(v_mascota, 'la mascota') || '.');
  ELSE
    INSERT INTO usuario.notificacion (noti_usua_id, noti_titulo, noti_mensaje)
    VALUES (NEW.soli_usua_id, 'Solicitud ' || lower(NEW.soli_estado),
            'Tu solicitud para ' || COALESCE(v_mascota, 'la mascota') || ' ahora esta: ' || NEW.soli_estado || '.');
  END IF;
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS trg_solicitud_notifica ON adopciones.solicitud_adopcion;
DROP TRIGGER IF EXISTS trg_solicitud_notifica_ins ON adopciones.solicitud_adopcion;
CREATE TRIGGER trg_solicitud_notifica_ins
AFTER INSERT ON adopciones.solicitud_adopcion
FOR EACH ROW EXECUTE FUNCTION adopciones.fn_notificar_solicitud();
CREATE TRIGGER trg_solicitud_notifica
AFTER UPDATE OF soli_estado ON adopciones.solicitud_adopcion
FOR EACH ROW WHEN (OLD.soli_estado IS DISTINCT FROM NEW.soli_estado)
EXECUTE FUNCTION adopciones.fn_notificar_solicitud();

-- 4.3 Notificacion cuando cambia el estado de una orden
CREATE OR REPLACE FUNCTION ecommerce.fn_notificar_orden() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO usuario.notificacion (noti_usua_id, noti_titulo, noti_mensaje)
  VALUES (NEW.orde_usua_id, 'Pedido #' || NEW.orde_id || ' ' || lower(NEW.orde_estado_pendiente),
          'Tu pedido #' || NEW.orde_id || ' ahora esta: ' || NEW.orde_estado_pendiente || '.');
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS trg_orden_notifica ON ecommerce.orden_compra;
CREATE TRIGGER trg_orden_notifica
AFTER UPDATE OF orde_estado_pendiente ON ecommerce.orden_compra
FOR EACH ROW
WHEN (OLD.orde_estado_pendiente IS DISTINCT FROM NEW.orde_estado_pendiente)
EXECUTE FUNCTION ecommerce.fn_notificar_orden();

-- ---------- 5. PROCEDIMIENTOS ALMACENADOS (COMMIT / ROLLBACK) ----------
-- Patron: el trabajo va en un sub-bloque con EXCEPTION; si algo falla se
-- marca v_ok = false y al salir se hace ROLLBACK, si no, COMMIT.
-- (PostgreSQL no permite COMMIT/ROLLBACK dentro del propio bloque EXCEPTION.)
-- Se deben invocar fuera de una transaccion abierta (modo autocommit).

-- 5.1 Registrar una compra: valida stock, crea orden, detalles, pago y descuenta stock
-- p_items = '[{"producto_id":1,"cantidad":2}, ...]'
CREATE OR REPLACE PROCEDURE ecommerce.sp_registrar_compra(
  p_usua_id integer, p_meto_id integer, p_items jsonb,
  INOUT p_orde_id integer DEFAULT NULL, INOUT p_error text DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE
  v_ok boolean := true;
  it record; v_prod record; v_total numeric;
BEGIN
  p_orde_id := NULL; p_error := NULL;
  BEGIN
    IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array' OR jsonb_array_length(p_items) = 0 THEN
      RAISE EXCEPTION 'La compra no tiene productos';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ecommerce.metodo_pago WHERE meto_id = p_meto_id) THEN
      RAISE EXCEPTION 'Metodo de pago no valido';
    END IF;

    INSERT INTO ecommerce.orden_compra (orde_usua_id, orde_total, orde_estado_pendiente)
    VALUES (p_usua_id, 0, 'Pagada') RETURNING orde_id INTO p_orde_id;

    FOR it IN SELECT (e->>'producto_id')::int AS prod_id, (e->>'cantidad')::int AS cantidad
                FROM jsonb_array_elements(p_items) e ORDER BY 1
    LOOP
      IF it.cantidad IS NULL OR it.cantidad <= 0 THEN
        RAISE EXCEPTION 'Cantidad no valida para el producto %', it.prod_id;
      END IF;
      SELECT prod_nombre, prod_precio, prod_stock INTO v_prod
        FROM ecommerce.producto WHERE prod_id = it.prod_id FOR UPDATE;
      IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto % no existe', it.prod_id;
      END IF;
      IF v_prod.prod_stock < it.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente para "%" (quedan %)', v_prod.prod_nombre, v_prod.prod_stock;
      END IF;
      INSERT INTO ecommerce.detalle_orden (deta_orde_id, deta_prod_id, deta_cantidad, deta_precio_unitario)
      VALUES (p_orde_id, it.prod_id, it.cantidad, v_prod.prod_precio);
      UPDATE ecommerce.producto SET prod_stock = prod_stock - it.cantidad WHERE prod_id = it.prod_id;
    END LOOP;

    v_total := usuario.fn_calcular_total_orden(p_orde_id);
    INSERT INTO ecommerce.pago (pago_orde_id, pago_monto, pago_meto_id)
    VALUES (p_orde_id, v_total, p_meto_id);

    DELETE FROM ecommerce.seleccion_producto
     WHERE sele_usua_id = p_usua_id AND sele_tipo_lista = 'Carrito';
  EXCEPTION WHEN OTHERS THEN
    v_ok := false; p_error := SQLERRM; p_orde_id := NULL;
  END;

  IF v_ok THEN COMMIT; ELSE ROLLBACK; END IF;
END $$;

-- 5.2 Cancelar una orden: devuelve el stock y marca la orden como Cancelada
CREATE OR REPLACE PROCEDURE ecommerce.sp_cancelar_orden(
  p_orde_id integer, INOUT p_error text DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE v_ok boolean := true; v_estado varchar(50);
BEGIN
  p_error := NULL;
  BEGIN
    SELECT orde_estado_pendiente INTO v_estado FROM ecommerce.orden_compra
     WHERE orde_id = p_orde_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'La orden % no existe', p_orde_id; END IF;
    IF v_estado NOT IN ('Pendiente','Pagada') THEN
      RAISE EXCEPTION 'No se puede cancelar una orden en estado %', v_estado;
    END IF;
    UPDATE ecommerce.producto p SET prod_stock = p.prod_stock + d.deta_cantidad
      FROM ecommerce.detalle_orden d
     WHERE d.deta_orde_id = p_orde_id AND p.prod_id = d.deta_prod_id;
    UPDATE ecommerce.orden_compra SET orde_estado_pendiente = 'Cancelada' WHERE orde_id = p_orde_id;
  EXCEPTION WHEN OTHERS THEN
    v_ok := false; p_error := SQLERRM;
  END;
  IF v_ok THEN COMMIT; ELSE ROLLBACK; END IF;
END $$;

-- 5.3 Resolver una solicitud de adopcion (Aprobada / Rechazada)
CREATE OR REPLACE PROCEDURE adopciones.sp_resolver_solicitud(
  p_soli_id integer, p_resuelto_por integer, p_estado text, p_comentario text,
  INOUT p_error text DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE
  v_ok boolean := true; v_soli record; v_masc_estado varchar(50);
BEGIN
  p_error := NULL;
  BEGIN
    IF p_estado NOT IN ('Aprobada','Rechazada') THEN
      RAISE EXCEPTION 'Estado no valido: %', p_estado;
    END IF;
    SELECT * INTO v_soli FROM adopciones.solicitud_adopcion WHERE soli_id = p_soli_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'La solicitud % no existe', p_soli_id; END IF;
    IF v_soli.soli_estado <> 'Pendiente' THEN
      RAISE EXCEPTION 'La solicitud ya fue resuelta (%)', v_soli.soli_estado;
    END IF;
    SELECT masc_estado_adopcion INTO v_masc_estado FROM adopciones.mascota
     WHERE masc_id = v_soli.soli_masc_id FOR UPDATE;
    IF p_estado = 'Aprobada' AND v_masc_estado = 'Adoptado' THEN
      RAISE EXCEPTION 'La mascota ya fue adoptada';
    END IF;

    UPDATE adopciones.solicitud_adopcion
       SET soli_estado = p_estado, soli_comentario_encargado = p_comentario,
           soli_fecha_respuesta = now(), soli_resuelto_por_id = p_resuelto_por
     WHERE soli_id = p_soli_id;

    IF p_estado = 'Aprobada' THEN
      UPDATE adopciones.mascota SET masc_estado_adopcion = 'Adoptado' WHERE masc_id = v_soli.soli_masc_id;
      UPDATE adopciones.solicitud_adopcion
         SET soli_estado = 'Rechazada', soli_fecha_respuesta = now(),
             soli_comentario_encargado = 'La mascota fue adoptada por otra solicitud.',
             soli_resuelto_por_id = p_resuelto_por
       WHERE soli_masc_id = v_soli.soli_masc_id AND soli_id <> p_soli_id AND soli_estado = 'Pendiente';
    ELSIF NOT EXISTS (SELECT 1 FROM adopciones.solicitud_adopcion
                       WHERE soli_masc_id = v_soli.soli_masc_id AND soli_estado = 'Pendiente') THEN
      UPDATE adopciones.mascota SET masc_estado_adopcion = 'Disponible'
       WHERE masc_id = v_soli.soli_masc_id AND masc_estado_adopcion = 'En proceso';
    END IF;
  EXCEPTION WHEN OTHERS THEN
    v_ok := false; p_error := SQLERRM;
  END;
  IF v_ok THEN COMMIT; ELSE ROLLBACK; END IF;
END $$;

-- ---------- 6. VISTA DE AUDITORIA (une las 16 tablas aud_*) ----------
CREATE OR REPLACE VIEW usuario.v_auditoria AS
SELECT 'especie'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_especie a
UNION ALL
SELECT 'mascota'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_mascota a
UNION ALL
SELECT 'raza'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_raza a
UNION ALL
SELECT 'refugio'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_refugio a
UNION ALL
SELECT 'seguimiento_adopcion'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_seguimiento_adopcion a
UNION ALL
SELECT 'solicitud_adopcion'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM adopciones.aud_solicitud_adopcion a
UNION ALL
SELECT 'categoria_producto'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_categoria_producto a
UNION ALL
SELECT 'detalle_orden'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_detalle_orden a
UNION ALL
SELECT 'metodo_pago'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_metodo_pago a
UNION ALL
SELECT 'orden_compra'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_orden_compra a
UNION ALL
SELECT 'pago'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_pago a
UNION ALL
SELECT 'producto'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_producto a
UNION ALL
SELECT 'seleccion_producto'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM ecommerce.aud_seleccion_producto a
UNION ALL
SELECT 'notificacion'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM usuario.aud_notificacion a
UNION ALL
SELECT 'role'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM usuario.aud_role a
UNION ALL
SELECT 'usuario'::varchar(50) AS tabla_afectada, a.usuario_operacion AS nombre_usuario, a.operacion, a.fecha_operacion,
       to_jsonb(a) - 'usuario_operacion' - 'operacion' - 'fecha_operacion' AS detalle_cambios FROM usuario.aud_usuario a;

-- ---------- 7. USUARIOS DE DEMOSTRACION ----------
-- Las contrasenas del respaldo eran de relleno. Estas son reales (bcrypt):
--   carlos.rojas@adopcommerce.com   Admin123*       (Administrador)
--   laura.gomez@peluditos.com       Encargado123*   (Encargada, refugio 1)
--   jorge.parada@huellita.com       Encargado123*   (Encargado, refugio 2)
--   diana.suarez@mundoanimal.com    Encargado123*   (Encargada, refugio 3)
--   andrea.mendoza@gmail.com        Cliente123*     (Usuario)
UPDATE usuario.usuario SET usua_password_hash = '$2b$12$oYychwXbZeo0YRBf4I/cAepMDegr/kBGiZEhQ1ftrv/cOuU8vc0ge'
 WHERE usua_email = 'carlos.rojas@adopcommerce.com';
UPDATE usuario.usuario SET usua_password_hash = '$2b$12$ufPiRF5rVpFVrzV1LK6vEe0KPboAHHSMR8bb1zShuo.8dbEBa6.EO'
 WHERE usua_email IN ('laura.gomez@peluditos.com','jorge.parada@huellita.com','diana.suarez@mundoanimal.com');
UPDATE usuario.usuario SET usua_password_hash = '$2b$12$gD4ag4t1YyENdzBmZcRHmuRi7kxWySjnboFh49XIqSZhGUXTK5V6u'
 WHERE usua_email = 'andrea.mendoza@gmail.com';
