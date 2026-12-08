-- =====================================================================
-- Paws&Shop - 03_Script_Base_Datos.sql
-- Base de datos: adopcion_ecommerce (PostgreSQL)
-- Crea TODO desde cero en una base vacia:
--   * 3 esquemas (adopciones, ecommerce, usuario), 17 tablas de negocio + 16 tablas de auditoria aud_*
--   * llaves primarias, UNIQUE, llaves foraneas y restricciones CHECK
--   * 3 funciones de negocio (+ 16 de auditoria y 3 de triggers), 3 procedimientos almacenados (COMMIT / ROLLBACK)
--   * triggers de auditoria (16) y triggers de negocio (total de la orden, notificaciones)
--   * vista usuario.v_auditoria
--   * SIN indices de optimizacion: se crean aparte con indices/02_indices_crear.sql
--   * datos iniciales (catalogos, usuarios de demostracion, mascotas y productos de ejemplo)
-- Uso:  psql -d adopcion_ecommerce -v ON_ERROR_STOP=1 -f 03_Script_Base_Datos.sql
-- (Los ~100.000 registros de prueba estan en 04_Respaldo.backup.)
-- Usuarios de demostracion (contrasena):
--   carlos.rojas@adopcommerce.com Admin123*  |  laura.gomez@peluditos.com Encargado123*
--   jorge.parada@huellita.com Encargado123*  |  diana.suarez@mundoanimal.com Encargado123*
--   andrea.mendoza@gmail.com Cliente123*
-- =====================================================================
--
-- PostgreSQL database dump
--


-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: adopciones; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA adopciones;


--
-- Name: ecommerce; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA ecommerce;


--
-- Name: usuario; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA usuario;


--
-- Name: fn_aud_especie(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_especie() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_especie (
			espe_id,
			espe_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.espe_id,
				NEW.espe_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_especie (
			espe_id,
			espe_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.espe_id,
				NEW.espe_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_especie (
			espe_id,
			espe_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.espe_id,
				OLD.espe_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_mascota(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_mascota() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_mascota (
			masc_id,
			masc_espe_id,
			masc_raza_id,
			masc_refu_id,
			masc_nombre,
			masc_edad_en_meses,
			masc_descripcion,
			masc_estado_adopcion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.masc_id,
				NEW.masc_espe_id,
				NEW.masc_raza_id,
				NEW.masc_refu_id,
				NEW.masc_nombre,
				NEW.masc_edad_en_meses,
				NEW.masc_descripcion,
				NEW.masc_estado_adopcion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_mascota (
			masc_id,
			masc_espe_id,
			masc_raza_id,
			masc_refu_id,
			masc_nombre,
			masc_edad_en_meses,
			masc_descripcion,
			masc_estado_adopcion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.masc_id,
				NEW.masc_espe_id,
				NEW.masc_raza_id,
				NEW.masc_refu_id,
				NEW.masc_nombre,
				NEW.masc_edad_en_meses,
				NEW.masc_descripcion,
				NEW.masc_estado_adopcion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_mascota (
			masc_id,
			masc_espe_id,
			masc_raza_id,
			masc_refu_id,
			masc_nombre,
			masc_edad_en_meses,
			masc_descripcion,
			masc_estado_adopcion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.masc_id,
				OLD.masc_espe_id,
				OLD.masc_raza_id,
				OLD.masc_refu_id,
				OLD.masc_nombre,
				OLD.masc_edad_en_meses,
				OLD.masc_descripcion,
				OLD.masc_estado_adopcion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_raza(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_raza() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_raza (
			raza_id,
			raza_espe_id,
			raza_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.raza_id,
				NEW.raza_espe_id,
				NEW.raza_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_raza (
			raza_id,
			raza_espe_id,
			raza_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.raza_id,
				NEW.raza_espe_id,
				NEW.raza_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_raza (
			raza_id,
			raza_espe_id,
			raza_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.raza_id,
				OLD.raza_espe_id,
				OLD.raza_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_refugio(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_refugio() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_refugio (
			refu_id,
			refu_nombre,
			refu_direccion,
			refu_telefono,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.refu_id,
				NEW.refu_nombre,
				NEW.refu_direccion,
				NEW.refu_telefono,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_refugio (
			refu_id,
			refu_nombre,
			refu_direccion,
			refu_telefono,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.refu_id,
				NEW.refu_nombre,
				NEW.refu_direccion,
				NEW.refu_telefono,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_refugio (
			refu_id,
			refu_nombre,
			refu_direccion,
			refu_telefono,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.refu_id,
				OLD.refu_nombre,
				OLD.refu_direccion,
				OLD.refu_telefono,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_seguimiento_adopcion(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_seguimiento_adopcion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_seguimiento_adopcion (
			segu_id,
			segu_soli_id,
			segu_fecha_reporte,
			segu_estado_salud,
			segu_observacion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.segu_id,
				NEW.segu_soli_id,
				NEW.segu_fecha_reporte,
				NEW.segu_estado_salud,
				NEW.segu_observacion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_seguimiento_adopcion (
			segu_id,
			segu_soli_id,
			segu_fecha_reporte,
			segu_estado_salud,
			segu_observacion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.segu_id,
				NEW.segu_soli_id,
				NEW.segu_fecha_reporte,
				NEW.segu_estado_salud,
				NEW.segu_observacion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_seguimiento_adopcion (
			segu_id,
			segu_soli_id,
			segu_fecha_reporte,
			segu_estado_salud,
			segu_observacion,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.segu_id,
				OLD.segu_soli_id,
				OLD.segu_fecha_reporte,
				OLD.segu_estado_salud,
				OLD.segu_observacion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_solicitud_adopcion(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_aud_solicitud_adopcion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO adopciones.aud_solicitud_adopcion (
			soli_id,
			soli_usua_id,
			soli_masc_id,
			soli_estado,
			soli_fecha_solicitud,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.soli_id,
				NEW.soli_usua_id,
				NEW.soli_masc_id,
				NEW.soli_estado,
				NEW.soli_fecha_solicitud,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO adopciones.aud_solicitud_adopcion (
			soli_id,
			soli_usua_id,
			soli_masc_id,
			soli_estado,
			soli_fecha_solicitud,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.soli_id,
				NEW.soli_usua_id,
				NEW.soli_masc_id,
				NEW.soli_estado,
				NEW.soli_fecha_solicitud,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO adopciones.aud_solicitud_adopcion (
			soli_id,
			soli_usua_id,
			soli_masc_id,
			soli_estado,
			soli_fecha_solicitud,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.soli_id,
				OLD.soli_usua_id,
				OLD.soli_masc_id,
				OLD.soli_estado,
				OLD.soli_fecha_solicitud,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_notificar_solicitud(); Type: FUNCTION; Schema: adopciones; Owner: -
--

CREATE FUNCTION adopciones.fn_notificar_solicitud() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: sp_resolver_solicitud(integer, integer, text, text, text); Type: PROCEDURE; Schema: adopciones; Owner: -
--

CREATE PROCEDURE adopciones.sp_resolver_solicitud(IN p_soli_id integer, IN p_resuelto_por integer, IN p_estado text, IN p_comentario text, INOUT p_error text DEFAULT NULL::text)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: fn_actualizar_total_orden(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_actualizar_total_orden() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE v_orde_id integer;
BEGIN
  v_orde_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.deta_orde_id ELSE NEW.deta_orde_id END;
  UPDATE ecommerce.orden_compra
     SET orde_total = usuario.fn_calcular_total_orden(v_orde_id)
   WHERE orde_id = v_orde_id;
  RETURN NULL;
END $$;


--
-- Name: fn_aud_categoria_producto(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_categoria_producto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_categoria_producto (
			cate_id,
			cate_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.cate_id,
				NEW.cate_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_categoria_producto (
			cate_id,
			cate_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.cate_id,
				NEW.cate_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_categoria_producto (
			cate_id,
			cate_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.cate_id,
				OLD.cate_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_detalle_orden(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_detalle_orden() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_detalle_orden (
			deta_id,
			deta_orde_id,
			deta_prod_id,
			deta_cantidad,
			deta_precio_unitario,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.deta_id,
				NEW.deta_orde_id,
				NEW.deta_prod_id,
				NEW.deta_cantidad,
				NEW.deta_precio_unitario,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_detalle_orden (
			deta_id,
			deta_orde_id,
			deta_prod_id,
			deta_cantidad,
			deta_precio_unitario,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.deta_id,
				NEW.deta_orde_id,
				NEW.deta_prod_id,
				NEW.deta_cantidad,
				NEW.deta_precio_unitario,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_detalle_orden (
			deta_id,
			deta_orde_id,
			deta_prod_id,
			deta_cantidad,
			deta_precio_unitario,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.deta_id,
				OLD.deta_orde_id,
				OLD.deta_prod_id,
				OLD.deta_cantidad,
				OLD.deta_precio_unitario,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_metodo_pago(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_metodo_pago() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_metodo_pago (
			meto_id,
			meto_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.meto_id,
				NEW.meto_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_metodo_pago (
			meto_id,
			meto_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.meto_id,
				NEW.meto_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_metodo_pago (
			meto_id,
			meto_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.meto_id,
				OLD.meto_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_orden_compra(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_orden_compra() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_orden_compra (
			orde_id,
			orde_usua_id,
			orde_total,
			orde_estado_pendiente,
			orde_fecha_compra,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.orde_id,
				NEW.orde_usua_id,
				NEW.orde_total,
				NEW.orde_estado_pendiente,
				NEW.orde_fecha_compra,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_orden_compra (
			orde_id,
			orde_usua_id,
			orde_total,
			orde_estado_pendiente,
			orde_fecha_compra,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.orde_id,
				NEW.orde_usua_id,
				NEW.orde_total,
				NEW.orde_estado_pendiente,
				NEW.orde_fecha_compra,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_orden_compra (
			orde_id,
			orde_usua_id,
			orde_total,
			orde_estado_pendiente,
			orde_fecha_compra,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.orde_id,
				OLD.orde_usua_id,
				OLD.orde_total,
				OLD.orde_estado_pendiente,
				OLD.orde_fecha_compra,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_pago(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_pago() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_pago (
			pago_id,
			pago_orde_id,
			pago_meto_id,
			pago_monto,
			pago_fecha_pago,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.pago_id,
				NEW.pago_orde_id,
				NEW.pago_meto_id,
				NEW.pago_monto,
				NEW.pago_fecha_pago,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_pago (
			pago_id,
			pago_orde_id,
			pago_meto_id,
			pago_monto,
			pago_fecha_pago,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.pago_id,
				NEW.pago_orde_id,
				NEW.pago_meto_id,
				NEW.pago_monto,
				NEW.pago_fecha_pago,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_pago (
			pago_id,
			pago_orde_id,
			pago_meto_id,
			pago_monto,
			pago_fecha_pago,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.pago_id,
				OLD.pago_orde_id,
				OLD.pago_meto_id,
				OLD.pago_monto,
				OLD.pago_fecha_pago,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_producto(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_producto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_producto (
			prod_id,
			prod_cate_id,
			prod_nombre,
			prod_descripcion,
			prod_precio,
			prod_stock,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.prod_id,
				NEW.prod_cate_id,
				NEW.prod_nombre,
				NEW.prod_descripcion,
				NEW.prod_precio,
				NEW.prod_stock,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_producto (
			prod_id,
			prod_cate_id,
			prod_nombre,
			prod_descripcion,
			prod_precio,
			prod_stock,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.prod_id,
				NEW.prod_cate_id,
				NEW.prod_nombre,
				NEW.prod_descripcion,
				NEW.prod_precio,
				NEW.prod_stock,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_producto (
			prod_id,
			prod_cate_id,
			prod_nombre,
			prod_descripcion,
			prod_precio,
			prod_stock,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.prod_id,
				OLD.prod_cate_id,
				OLD.prod_nombre,
				OLD.prod_descripcion,
				OLD.prod_precio,
				OLD.prod_stock,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_seleccion_producto(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_aud_seleccion_producto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ecommerce.aud_seleccion_producto (
			sele_id,
			sele_usua_id,
			sele_prod_id,
			sele_tipo_lista,
			sele_cantidad,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.sele_id,
				NEW.sele_usua_id,
				NEW.sele_prod_id,
				NEW.sele_tipo_lista,
				NEW.sele_cantidad,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO ecommerce.aud_seleccion_producto (
			sele_id,
			sele_usua_id,
			sele_prod_id,
			sele_tipo_lista,
			sele_cantidad,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.sele_id,
				NEW.sele_usua_id,
				NEW.sele_prod_id,
				NEW.sele_tipo_lista,
				NEW.sele_cantidad,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO ecommerce.aud_seleccion_producto (
			sele_id,
			sele_usua_id,
			sele_prod_id,
			sele_tipo_lista,
			sele_cantidad,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.sele_id,
				OLD.sele_usua_id,
				OLD.sele_prod_id,
				OLD.sele_tipo_lista,
				OLD.sele_cantidad,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_notificar_orden(); Type: FUNCTION; Schema: ecommerce; Owner: -
--

CREATE FUNCTION ecommerce.fn_notificar_orden() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO usuario.notificacion (noti_usua_id, noti_titulo, noti_mensaje)
  VALUES (NEW.orde_usua_id, 'Pedido #' || NEW.orde_id || ' ' || lower(NEW.orde_estado_pendiente),
          'Tu pedido #' || NEW.orde_id || ' ahora esta: ' || NEW.orde_estado_pendiente || '.');
  RETURN NULL;
END $$;


--
-- Name: sp_cancelar_orden(integer, text); Type: PROCEDURE; Schema: ecommerce; Owner: -
--

CREATE PROCEDURE ecommerce.sp_cancelar_orden(IN p_orde_id integer, INOUT p_error text DEFAULT NULL::text)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: sp_registrar_compra(integer, integer, jsonb, integer, text); Type: PROCEDURE; Schema: ecommerce; Owner: -
--

CREATE PROCEDURE ecommerce.sp_registrar_compra(IN p_usua_id integer, IN p_meto_id integer, IN p_items jsonb, INOUT p_orde_id integer DEFAULT NULL::integer, INOUT p_error text DEFAULT NULL::text)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: fn_aud_notificacion(); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_aud_notificacion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO usuario.aud_notificacion
		VALUES (NEW.noti_id, NEW.noti_usua_id, 
				NEW.noti_titulo, NEW.noti_mensaje, NEW.noti_leida,
				NEW.noti_fecha_creacion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO usuario.aud_notificacion
		VALUES (NEW.noti_id, 
				NEW.noti_usua_id, 
				NEW.noti_titulo, 
				NEW.noti_mensaje, 
				NEW.noti_leida,
				NEW.noti_fecha_creacion,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO usuario.aud_notificacion
		VALUES (OLD.noti_id, OLD.noti_usua_id, OLD.noti_titulo, OLD.noti_mensaje, OLD.noti_leida,
				OLD.noti_fecha_creacion, CURRENT_TIMESTAMP, CURRENT_USER, 'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END ;
$$;


--
-- Name: fn_aud_role(); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_aud_role() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO usuario.aud_role (
			role_id,
			role_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.role_id,
				NEW.role_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO usuario.aud_role (
			role_id,
			role_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.role_id,
				NEW.role_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO usuario.aud_role (
			role_id,
			role_nombre,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.role_id,
				OLD.role_nombre,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_aud_usuario(); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_aud_usuario() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO usuario.aud_usuario (
			usua_id,
			usua_role_id,
			usua_refu_id,
			usua_nombre_completo,
			usua_email,
			usua_password_hash,
			usua_fecha_registro,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.usua_id,
				NEW.usua_role_id,
				NEW.usua_refu_id,
				NEW.usua_nombre_completo,
				NEW.usua_email,
				NEW.usua_password_hash,
				NEW.usua_fecha_registro,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'I');
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO usuario.aud_usuario (
			usua_id,
			usua_role_id,
			usua_refu_id,
			usua_nombre_completo,
			usua_email,
			usua_password_hash,
			usua_fecha_registro,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (NEW.usua_id,
				NEW.usua_role_id,
				NEW.usua_refu_id,
				NEW.usua_nombre_completo,
				NEW.usua_email,
				NEW.usua_password_hash,
				NEW.usua_fecha_registro,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'U');
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN
		INSERT INTO usuario.aud_usuario (
			usua_id,
			usua_role_id,
			usua_refu_id,
			usua_nombre_completo,
			usua_email,
			usua_password_hash,
			usua_fecha_registro,
			fecha_operacion,
			usuario_operacion,
			operacion)
		VALUES (OLD.usua_id,
				OLD.usua_role_id,
				OLD.usua_refu_id,
				OLD.usua_nombre_completo,
				OLD.usua_email,
				OLD.usua_password_hash,
				OLD.usua_fecha_registro,
				CURRENT_TIMESTAMP,
				CURRENT_USER,
				'D');
		RETURN OLD;
	END IF;
	RETURN NULL;
END;
$$;


--
-- Name: fn_calcular_total_orden(integer); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_calcular_total_orden(p_orde_id integer) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_total DECIMAL(10,2);
BEGIN
    -- Se calcula la suma de (cantidad * precio) para todos los productos de la orden
    SELECT COALESCE(SUM(deta_cantidad * deta_precio_unitario), 0) INTO v_total
    FROM ecommerce.detalle_orden
    WHERE deta_orde_id = p_orde_id;

    RETURN v_total;
END;
$$;


--
-- Name: fn_total_mascotas_refugio(integer); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_total_mascotas_refugio(p_refu_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE 
	total INT;
BEGIN
	SELECT COUNT(*) INTO total
	FROM adopciones.mascota m 
	JOIN adopciones.refugio r ON m.masc_refu_id=r.refu_id
	WHERE r.refu_id=p_refu_id;
	return total;
END;
$$;


--
-- Name: fn_total_mascotas_registradas(integer); Type: FUNCTION; Schema: usuario; Owner: -
--

CREATE FUNCTION usuario.fn_total_mascotas_registradas(p_espe_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
	total_mascotas INT;
BEGIN
	SELECT COUNT(*) INTO total_mascotas
	FROM adopciones.mascota m 
	JOIN adopciones.especie e ON m.masc_espe_id=e.espe_id
	WHERE e.espe_id=p_espe_id;
	RETURN total_mascotas;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: aud_especie; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_especie (
    espe_id integer,
    espe_nombre character varying(50),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_mascota; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_mascota (
    masc_id integer,
    masc_espe_id integer,
    masc_raza_id integer,
    masc_refu_id integer,
    masc_nombre character varying(100),
    masc_edad_en_meses integer,
    masc_descripcion text,
    masc_estado_adopcion character varying(50),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_raza; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_raza (
    raza_id integer,
    raza_espe_id integer,
    raza_nombre character varying(100),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_refugio; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_refugio (
    refu_id integer,
    refu_nombre character varying(100),
    refu_direccion character varying(255),
    refu_telefono character varying(20),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_seguimiento_adopcion; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_seguimiento_adopcion (
    segu_id integer,
    segu_soli_id integer,
    segu_fecha_reporte timestamp without time zone,
    segu_estado_salud character varying(50),
    segu_observacion text,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_solicitud_adopcion; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.aud_solicitud_adopcion (
    soli_id integer,
    soli_usua_id integer,
    soli_masc_id integer,
    soli_estado character varying(50),
    soli_fecha_solicitud timestamp without time zone,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: especie; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.especie (
    espe_id integer NOT NULL,
    espe_nombre character varying(50) NOT NULL
);


--
-- Name: especie_espe_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.especie ALTER COLUMN espe_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.especie_espe_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: favorito_mascota; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.favorito_mascota (
    favo_usua_id integer NOT NULL,
    favo_masc_id integer NOT NULL,
    favo_fecha timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: mascota; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.mascota (
    masc_id integer NOT NULL,
    masc_espe_id integer NOT NULL,
    masc_raza_id integer,
    masc_refu_id integer NOT NULL,
    masc_nombre character varying(100),
    masc_edad_en_meses integer,
    masc_descripcion text,
    masc_estado_adopcion character varying(50),
    masc_imagen_url text,
    CONSTRAINT ck_mascota_edad CHECK ((masc_edad_en_meses >= 0)),
    CONSTRAINT ck_mascota_estado CHECK (((masc_estado_adopcion)::text = ANY ((ARRAY['Disponible'::character varying, 'En proceso'::character varying, 'Adoptado'::character varying])::text[])))
);


--
-- Name: mascota_masc_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.mascota ALTER COLUMN masc_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.mascota_masc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: raza; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.raza (
    raza_id integer NOT NULL,
    raza_espe_id integer NOT NULL,
    raza_nombre character varying(100) NOT NULL
);


--
-- Name: raza_raza_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.raza ALTER COLUMN raza_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.raza_raza_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: refugio; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.refugio (
    refu_id integer NOT NULL,
    refu_nombre character varying(100) NOT NULL,
    refu_direccion character varying(255),
    refu_telefono character varying(20),
    refu_latitud double precision,
    refu_longitud double precision
);


--
-- Name: refugio_refu_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.refugio ALTER COLUMN refu_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.refugio_refu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: seguimiento_adopcion; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.seguimiento_adopcion (
    segu_id integer NOT NULL,
    segu_soli_id integer NOT NULL,
    segu_fecha_reporte timestamp without time zone DEFAULT now() NOT NULL,
    segu_estado_salud character varying(50) NOT NULL,
    segu_observacion text
);


--
-- Name: seguimiento_adopcion_segu_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.seguimiento_adopcion ALTER COLUMN segu_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.seguimiento_adopcion_segu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: solicitud_adopcion; Type: TABLE; Schema: adopciones; Owner: -
--

CREATE TABLE adopciones.solicitud_adopcion (
    soli_id integer NOT NULL,
    soli_usua_id integer NOT NULL,
    soli_masc_id integer NOT NULL,
    soli_estado character varying(50) NOT NULL,
    soli_fecha_solicitud timestamp without time zone DEFAULT now() NOT NULL,
    soli_nombre_contacto character varying(150),
    soli_fecha_nacimiento date,
    soli_telefono character varying(30),
    soli_email_contacto character varying(100),
    soli_direccion character varying(255),
    soli_tipo_vivienda character varying(50),
    soli_vivienda_permite_mascotas boolean,
    soli_tiene_patio boolean,
    soli_tiene_cercas boolean,
    soli_personas_hogar integer,
    soli_tuvo_mascotas boolean,
    soli_mascotas_vacunadas boolean,
    soli_mascotas_esterilizadas boolean,
    soli_horas_solo integer,
    soli_responsable_viajes text,
    soli_motivo text,
    soli_comentario_encargado text,
    soli_fecha_respuesta timestamp without time zone,
    soli_resuelto_por_id integer,
    CONSTRAINT ck_solicitud_estado CHECK (((soli_estado)::text = ANY ((ARRAY['Pendiente'::character varying, 'Aprobada'::character varying, 'Rechazada'::character varying])::text[])))
);


--
-- Name: solicitud_adopcion_soli_id_seq; Type: SEQUENCE; Schema: adopciones; Owner: -
--

ALTER TABLE adopciones.solicitud_adopcion ALTER COLUMN soli_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME adopciones.solicitud_adopcion_soli_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: aud_categoria_producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_categoria_producto (
    cate_id integer,
    cate_nombre character varying(100),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_detalle_orden; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_detalle_orden (
    deta_id integer,
    deta_orde_id integer,
    deta_prod_id integer,
    deta_cantidad integer,
    deta_precio_unitario numeric(10,2),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_metodo_pago; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_metodo_pago (
    meto_id integer,
    meto_nombre character varying(50),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_orden_compra; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_orden_compra (
    orde_id integer,
    orde_usua_id integer,
    orde_total numeric(10,2),
    orde_estado_pendiente character varying(50),
    orde_fecha_compra timestamp without time zone,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_pago; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_pago (
    pago_id integer,
    pago_orde_id integer,
    pago_meto_id integer,
    pago_monto numeric(10,2),
    pago_fecha_pago timestamp without time zone,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_producto (
    prod_id integer,
    prod_cate_id integer,
    prod_nombre character varying(100),
    prod_descripcion text,
    prod_precio numeric(10,2),
    prod_stock integer,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_seleccion_producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.aud_seleccion_producto (
    sele_id integer,
    sele_usua_id integer,
    sele_prod_id integer,
    sele_tipo_lista character varying(20),
    sele_cantidad integer,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: categoria_producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.categoria_producto (
    cate_id integer NOT NULL,
    cate_nombre character varying(100) NOT NULL
);


--
-- Name: categoria_producto_cate_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.categoria_producto ALTER COLUMN cate_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.categoria_producto_cate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: detalle_orden; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.detalle_orden (
    deta_id integer NOT NULL,
    deta_orde_id integer NOT NULL,
    deta_prod_id integer NOT NULL,
    deta_cantidad integer NOT NULL,
    deta_precio_unitario numeric(10,2) NOT NULL,
    CONSTRAINT ck_detalle_cantidad CHECK ((deta_cantidad > 0)),
    CONSTRAINT ck_detalle_precio CHECK ((deta_precio_unitario >= (0)::numeric))
);


--
-- Name: detalle_orden_deta_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.detalle_orden ALTER COLUMN deta_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.detalle_orden_deta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: metodo_pago; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.metodo_pago (
    meto_id integer NOT NULL,
    meto_nombre character varying(50) NOT NULL
);


--
-- Name: metodo_pago_meto_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.metodo_pago ALTER COLUMN meto_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.metodo_pago_meto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: orden_compra; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.orden_compra (
    orde_id integer NOT NULL,
    orde_usua_id integer NOT NULL,
    orde_total numeric(10,2) NOT NULL,
    orde_estado_pendiente character varying(50) NOT NULL,
    orde_fecha_compra timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_orden_estado CHECK (((orde_estado_pendiente)::text = ANY ((ARRAY['Pendiente'::character varying, 'Pagada'::character varying, 'Enviada'::character varying, 'Entregada'::character varying, 'Cancelada'::character varying])::text[]))),
    CONSTRAINT ck_orden_total CHECK ((orde_total >= (0)::numeric))
);


--
-- Name: orden_compra_orde_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.orden_compra ALTER COLUMN orde_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.orden_compra_orde_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pago; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.pago (
    pago_id integer NOT NULL,
    pago_orde_id integer NOT NULL,
    pago_monto numeric(10,2) NOT NULL,
    pago_fecha_pago timestamp without time zone DEFAULT now() NOT NULL,
    pago_meto_id integer NOT NULL,
    CONSTRAINT ck_pago_monto CHECK ((pago_monto >= (0)::numeric))
);


--
-- Name: pago_pago_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.pago ALTER COLUMN pago_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.pago_pago_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.producto (
    prod_id integer NOT NULL,
    prod_cate_id integer NOT NULL,
    prod_nombre character varying(100),
    prod_descripcion text,
    prod_precio numeric(10,2) NOT NULL,
    prod_stock integer NOT NULL,
    prod_imagen_url text,
    CONSTRAINT ck_producto_precio CHECK ((prod_precio >= (0)::numeric)),
    CONSTRAINT ck_producto_stock CHECK ((prod_stock >= 0))
);


--
-- Name: producto_prod_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.producto ALTER COLUMN prod_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.producto_prod_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: seleccion_producto; Type: TABLE; Schema: ecommerce; Owner: -
--

CREATE TABLE ecommerce.seleccion_producto (
    sele_id integer NOT NULL,
    sele_usua_id integer NOT NULL,
    sele_prod_id integer NOT NULL,
    sele_tipo_lista character varying(20) NOT NULL,
    sele_cantidad integer NOT NULL,
    CONSTRAINT ck_seleccion_cantidad CHECK ((sele_cantidad > 0)),
    CONSTRAINT ck_seleccion_tipo CHECK (((sele_tipo_lista)::text = ANY ((ARRAY['Carrito'::character varying, 'Favoritos'::character varying])::text[])))
);


--
-- Name: seleccion_producto_sele_id_seq; Type: SEQUENCE; Schema: ecommerce; Owner: -
--

ALTER TABLE ecommerce.seleccion_producto ALTER COLUMN sele_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME ecommerce.seleccion_producto_sele_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: aud_notificacion; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.aud_notificacion (
    noti_id integer,
    noti_usua_id integer,
    noti_titulo character varying(100),
    noti_mensaje text,
    noti_leida boolean,
    noti_fecha_creacion timestamp without time zone,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_role; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.aud_role (
    role_id integer,
    role_nombre character varying(50),
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: aud_usuario; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.aud_usuario (
    usua_id integer,
    usua_role_id integer,
    usua_refu_id integer,
    usua_nombre_completo character varying(100),
    usua_email character varying(100),
    usua_password_hash character varying(225),
    usua_fecha_registro timestamp without time zone,
    fecha_operacion timestamp without time zone NOT NULL,
    usuario_operacion character varying(100) NOT NULL,
    operacion character varying(1) NOT NULL
);


--
-- Name: notificacion; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.notificacion (
    noti_id integer NOT NULL,
    noti_usua_id integer NOT NULL,
    noti_titulo character varying(100) NOT NULL,
    noti_mensaje text NOT NULL,
    noti_leida boolean DEFAULT false NOT NULL,
    noti_fecha_creacion timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: notificacion_noti_id_seq; Type: SEQUENCE; Schema: usuario; Owner: -
--

ALTER TABLE usuario.notificacion ALTER COLUMN noti_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usuario.notificacion_noti_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: role; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.role (
    role_id integer NOT NULL,
    role_nombre character varying(50) NOT NULL
);


--
-- Name: role_role_id_seq; Type: SEQUENCE; Schema: usuario; Owner: -
--

ALTER TABLE usuario.role ALTER COLUMN role_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usuario.role_role_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuario; Type: TABLE; Schema: usuario; Owner: -
--

CREATE TABLE usuario.usuario (
    usua_id integer NOT NULL,
    usua_role_id integer NOT NULL,
    usua_refu_id integer,
    usua_nombre_completo character varying(100) NOT NULL,
    usua_email character varying(100) NOT NULL,
    usua_password_hash character varying(225) NOT NULL,
    usua_fecha_registro timestamp without time zone DEFAULT now() NOT NULL,
    usua_fecha_nacimiento date,
    usua_telefono character varying(30),
    usua_direccion character varying(255),
    usua_tipo_documento character varying(5),
    usua_numero_documento character varying(20),
    usua_foto_url text
);


--
-- Name: usuario_usua_id_seq; Type: SEQUENCE; Schema: usuario; Owner: -
--

ALTER TABLE usuario.usuario ALTER COLUMN usua_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usuario.usuario_usua_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: v_auditoria; Type: VIEW; Schema: usuario; Owner: -
--

CREATE VIEW usuario.v_auditoria AS
 SELECT 'especie'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_especie a
UNION ALL
 SELECT 'mascota'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_mascota a
UNION ALL
 SELECT 'raza'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_raza a
UNION ALL
 SELECT 'refugio'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_refugio a
UNION ALL
 SELECT 'seguimiento_adopcion'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_seguimiento_adopcion a
UNION ALL
 SELECT 'solicitud_adopcion'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM adopciones.aud_solicitud_adopcion a
UNION ALL
 SELECT 'categoria_producto'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_categoria_producto a
UNION ALL
 SELECT 'detalle_orden'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_detalle_orden a
UNION ALL
 SELECT 'metodo_pago'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_metodo_pago a
UNION ALL
 SELECT 'orden_compra'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_orden_compra a
UNION ALL
 SELECT 'pago'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_pago a
UNION ALL
 SELECT 'producto'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_producto a
UNION ALL
 SELECT 'seleccion_producto'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM ecommerce.aud_seleccion_producto a
UNION ALL
 SELECT 'notificacion'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM usuario.aud_notificacion a
UNION ALL
 SELECT 'role'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM usuario.aud_role a
UNION ALL
 SELECT 'usuario'::character varying(50) AS tabla_afectada,
    a.usuario_operacion AS nombre_usuario,
    a.operacion,
    a.fecha_operacion,
    (((to_jsonb(a.*) - 'usuario_operacion'::text) - 'operacion'::text) - 'fecha_operacion'::text) AS detalle_cambios
   FROM usuario.aud_usuario a;


--
-- Name: especie pk_especie; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.especie
    ADD CONSTRAINT pk_especie PRIMARY KEY (espe_id);


--
-- Name: favorito_mascota pk_favorito_mascota; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.favorito_mascota
    ADD CONSTRAINT pk_favorito_mascota PRIMARY KEY (favo_usua_id, favo_masc_id);


--
-- Name: mascota pk_mascota; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.mascota
    ADD CONSTRAINT pk_mascota PRIMARY KEY (masc_id);


--
-- Name: raza pk_raza; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.raza
    ADD CONSTRAINT pk_raza PRIMARY KEY (raza_id);


--
-- Name: refugio pk_refugio; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.refugio
    ADD CONSTRAINT pk_refugio PRIMARY KEY (refu_id);


--
-- Name: seguimiento_adopcion pk_seguimiento_adopcion; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.seguimiento_adopcion
    ADD CONSTRAINT pk_seguimiento_adopcion PRIMARY KEY (segu_id);


--
-- Name: solicitud_adopcion pk_solicitud_adopcion; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.solicitud_adopcion
    ADD CONSTRAINT pk_solicitud_adopcion PRIMARY KEY (soli_id);


--
-- Name: especie uq_especie_nombre; Type: CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.especie
    ADD CONSTRAINT uq_especie_nombre UNIQUE (espe_nombre);


--
-- Name: categoria_producto pk_categoria_producto; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.categoria_producto
    ADD CONSTRAINT pk_categoria_producto PRIMARY KEY (cate_id);


--
-- Name: detalle_orden pk_detalle_orden; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.detalle_orden
    ADD CONSTRAINT pk_detalle_orden PRIMARY KEY (deta_id);


--
-- Name: metodo_pago pk_metodo_pago; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.metodo_pago
    ADD CONSTRAINT pk_metodo_pago PRIMARY KEY (meto_id);


--
-- Name: orden_compra pk_orden_compra; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.orden_compra
    ADD CONSTRAINT pk_orden_compra PRIMARY KEY (orde_id);


--
-- Name: pago pk_pago; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.pago
    ADD CONSTRAINT pk_pago PRIMARY KEY (pago_id);


--
-- Name: producto pk_producto; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.producto
    ADD CONSTRAINT pk_producto PRIMARY KEY (prod_id);


--
-- Name: seleccion_producto pk_seleccion_producto; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.seleccion_producto
    ADD CONSTRAINT pk_seleccion_producto PRIMARY KEY (sele_id);


--
-- Name: categoria_producto uq_categoria_producto_nombre; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.categoria_producto
    ADD CONSTRAINT uq_categoria_producto_nombre UNIQUE (cate_nombre);


--
-- Name: metodo_pago uq_metodo_pago_nombre; Type: CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.metodo_pago
    ADD CONSTRAINT uq_metodo_pago_nombre UNIQUE (meto_nombre);


--
-- Name: notificacion pk_notificacion; Type: CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.notificacion
    ADD CONSTRAINT pk_notificacion PRIMARY KEY (noti_id);


--
-- Name: role pk_role; Type: CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.role
    ADD CONSTRAINT pk_role PRIMARY KEY (role_id);


--
-- Name: usuario pk_usuario; Type: CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY (usua_id);


--
-- Name: role uq_role_nombre; Type: CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.role
    ADD CONSTRAINT uq_role_nombre UNIQUE (role_nombre);


--
-- Name: usuario uq_usuario_email_rol; Type: CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.usuario
    ADD CONSTRAINT uq_usuario_email_rol UNIQUE (usua_email, usua_role_id);


--
-- Name: especie trg_aud_especie; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_especie AFTER INSERT OR DELETE OR UPDATE ON adopciones.especie FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_especie();


--
-- Name: mascota trg_aud_mascota; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_mascota AFTER INSERT OR DELETE OR UPDATE ON adopciones.mascota FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_mascota();


--
-- Name: raza trg_aud_raza; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_raza AFTER INSERT OR DELETE OR UPDATE ON adopciones.raza FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_raza();


--
-- Name: refugio trg_aud_refugio; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_refugio AFTER INSERT OR DELETE OR UPDATE ON adopciones.refugio FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_refugio();


--
-- Name: seguimiento_adopcion trg_aud_seguimiento_adopcion; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_seguimiento_adopcion AFTER INSERT OR DELETE OR UPDATE ON adopciones.seguimiento_adopcion FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_seguimiento_adopcion();


--
-- Name: solicitud_adopcion trg_aud_solicitud_adopcion; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_aud_solicitud_adopcion AFTER INSERT OR DELETE OR UPDATE ON adopciones.solicitud_adopcion FOR EACH ROW EXECUTE FUNCTION adopciones.fn_aud_solicitud_adopcion();


--
-- Name: solicitud_adopcion trg_solicitud_notifica; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_solicitud_notifica AFTER UPDATE OF soli_estado ON adopciones.solicitud_adopcion FOR EACH ROW WHEN (((old.soli_estado)::text IS DISTINCT FROM (new.soli_estado)::text)) EXECUTE FUNCTION adopciones.fn_notificar_solicitud();


--
-- Name: solicitud_adopcion trg_solicitud_notifica_ins; Type: TRIGGER; Schema: adopciones; Owner: -
--

CREATE TRIGGER trg_solicitud_notifica_ins AFTER INSERT ON adopciones.solicitud_adopcion FOR EACH ROW EXECUTE FUNCTION adopciones.fn_notificar_solicitud();


--
-- Name: categoria_producto trg_aud_categoria_producto; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_categoria_producto AFTER INSERT OR DELETE OR UPDATE ON ecommerce.categoria_producto FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_categoria_producto();


--
-- Name: detalle_orden trg_aud_detalle_orden; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_detalle_orden AFTER INSERT OR DELETE OR UPDATE ON ecommerce.detalle_orden FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_detalle_orden();


--
-- Name: metodo_pago trg_aud_metodo_pago; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_metodo_pago AFTER INSERT OR DELETE OR UPDATE ON ecommerce.metodo_pago FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_metodo_pago();


--
-- Name: orden_compra trg_aud_orden_compra; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_orden_compra AFTER INSERT OR DELETE OR UPDATE ON ecommerce.orden_compra FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_orden_compra();


--
-- Name: pago trg_aud_pago; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_pago AFTER INSERT OR DELETE OR UPDATE ON ecommerce.pago FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_pago();


--
-- Name: producto trg_aud_producto; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_producto AFTER INSERT OR DELETE OR UPDATE ON ecommerce.producto FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_producto();


--
-- Name: seleccion_producto trg_aud_seleccion_producto; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_aud_seleccion_producto AFTER INSERT OR DELETE OR UPDATE ON ecommerce.seleccion_producto FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_aud_seleccion_producto();


--
-- Name: detalle_orden trg_detalle_actualiza_total; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_detalle_actualiza_total AFTER INSERT OR DELETE OR UPDATE ON ecommerce.detalle_orden FOR EACH ROW EXECUTE FUNCTION ecommerce.fn_actualizar_total_orden();


--
-- Name: orden_compra trg_orden_notifica; Type: TRIGGER; Schema: ecommerce; Owner: -
--

CREATE TRIGGER trg_orden_notifica AFTER UPDATE OF orde_estado_pendiente ON ecommerce.orden_compra FOR EACH ROW WHEN (((old.orde_estado_pendiente)::text IS DISTINCT FROM (new.orde_estado_pendiente)::text)) EXECUTE FUNCTION ecommerce.fn_notificar_orden();


--
-- Name: notificacion trg_aud_notificacion; Type: TRIGGER; Schema: usuario; Owner: -
--

CREATE TRIGGER trg_aud_notificacion AFTER INSERT OR DELETE OR UPDATE ON usuario.notificacion FOR EACH ROW EXECUTE FUNCTION usuario.fn_aud_notificacion();


--
-- Name: role trg_aud_role; Type: TRIGGER; Schema: usuario; Owner: -
--

CREATE TRIGGER trg_aud_role AFTER INSERT OR DELETE OR UPDATE ON usuario.role FOR EACH ROW EXECUTE FUNCTION usuario.fn_aud_role();


--
-- Name: usuario trg_aud_usuario; Type: TRIGGER; Schema: usuario; Owner: -
--

CREATE TRIGGER trg_aud_usuario AFTER INSERT OR DELETE OR UPDATE ON usuario.usuario FOR EACH ROW EXECUTE FUNCTION usuario.fn_aud_usuario();


--
-- Name: favorito_mascota favorito_mascota_favo_masc_id_fkey; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.favorito_mascota
    ADD CONSTRAINT favorito_mascota_favo_masc_id_fkey FOREIGN KEY (favo_masc_id) REFERENCES adopciones.mascota(masc_id) ON DELETE CASCADE;


--
-- Name: favorito_mascota favorito_mascota_favo_usua_id_fkey; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.favorito_mascota
    ADD CONSTRAINT favorito_mascota_favo_usua_id_fkey FOREIGN KEY (favo_usua_id) REFERENCES usuario.usuario(usua_id) ON DELETE CASCADE;


--
-- Name: mascota fk_mascota_especie; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.mascota
    ADD CONSTRAINT fk_mascota_especie FOREIGN KEY (masc_espe_id) REFERENCES adopciones.especie(espe_id);


--
-- Name: mascota fk_mascota_raza; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.mascota
    ADD CONSTRAINT fk_mascota_raza FOREIGN KEY (masc_raza_id) REFERENCES adopciones.raza(raza_id);


--
-- Name: mascota fk_mascota_refugio; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.mascota
    ADD CONSTRAINT fk_mascota_refugio FOREIGN KEY (masc_refu_id) REFERENCES adopciones.refugio(refu_id);


--
-- Name: raza fk_raza_especie; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.raza
    ADD CONSTRAINT fk_raza_especie FOREIGN KEY (raza_espe_id) REFERENCES adopciones.especie(espe_id);


--
-- Name: seguimiento_adopcion fk_seguimiento_adopcion_solicitud_adopcion; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.seguimiento_adopcion
    ADD CONSTRAINT fk_seguimiento_adopcion_solicitud_adopcion FOREIGN KEY (segu_soli_id) REFERENCES adopciones.solicitud_adopcion(soli_id);


--
-- Name: solicitud_adopcion fk_solicitud_adopcion_mascota; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.solicitud_adopcion
    ADD CONSTRAINT fk_solicitud_adopcion_mascota FOREIGN KEY (soli_masc_id) REFERENCES adopciones.mascota(masc_id);


--
-- Name: solicitud_adopcion fk_solicitud_adopcion_usuario; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.solicitud_adopcion
    ADD CONSTRAINT fk_solicitud_adopcion_usuario FOREIGN KEY (soli_usua_id) REFERENCES usuario.usuario(usua_id);


--
-- Name: solicitud_adopcion fk_solicitud_resuelto_por; Type: FK CONSTRAINT; Schema: adopciones; Owner: -
--

ALTER TABLE ONLY adopciones.solicitud_adopcion
    ADD CONSTRAINT fk_solicitud_resuelto_por FOREIGN KEY (soli_resuelto_por_id) REFERENCES usuario.usuario(usua_id) ON DELETE SET NULL;


--
-- Name: detalle_orden fk_detalle_orden_orden_compra; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.detalle_orden
    ADD CONSTRAINT fk_detalle_orden_orden_compra FOREIGN KEY (deta_orde_id) REFERENCES ecommerce.orden_compra(orde_id);


--
-- Name: detalle_orden fk_detalle_orden_producto; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.detalle_orden
    ADD CONSTRAINT fk_detalle_orden_producto FOREIGN KEY (deta_prod_id) REFERENCES ecommerce.producto(prod_id);


--
-- Name: orden_compra fk_orden_compra_usuario; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.orden_compra
    ADD CONSTRAINT fk_orden_compra_usuario FOREIGN KEY (orde_usua_id) REFERENCES usuario.usuario(usua_id);


--
-- Name: pago fk_pago_metodo_pago; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.pago
    ADD CONSTRAINT fk_pago_metodo_pago FOREIGN KEY (pago_meto_id) REFERENCES ecommerce.metodo_pago(meto_id);


--
-- Name: pago fk_pago_orden_compra; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.pago
    ADD CONSTRAINT fk_pago_orden_compra FOREIGN KEY (pago_orde_id) REFERENCES ecommerce.orden_compra(orde_id);


--
-- Name: producto fk_producto_caegoria_producto; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.producto
    ADD CONSTRAINT fk_producto_caegoria_producto FOREIGN KEY (prod_cate_id) REFERENCES ecommerce.categoria_producto(cate_id);


--
-- Name: seleccion_producto fk_seleccion_producto_producto; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.seleccion_producto
    ADD CONSTRAINT fk_seleccion_producto_producto FOREIGN KEY (sele_prod_id) REFERENCES ecommerce.producto(prod_id);


--
-- Name: seleccion_producto fk_seleccion_producto_usuario; Type: FK CONSTRAINT; Schema: ecommerce; Owner: -
--

ALTER TABLE ONLY ecommerce.seleccion_producto
    ADD CONSTRAINT fk_seleccion_producto_usuario FOREIGN KEY (sele_usua_id) REFERENCES usuario.usuario(usua_id);


--
-- Name: notificacion fk_notificacion_usuario; Type: FK CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.notificacion
    ADD CONSTRAINT fk_notificacion_usuario FOREIGN KEY (noti_usua_id) REFERENCES usuario.usuario(usua_id);


--
-- Name: usuario fk_usuario_refugio; Type: FK CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.usuario
    ADD CONSTRAINT fk_usuario_refugio FOREIGN KEY (usua_refu_id) REFERENCES adopciones.refugio(refu_id);


--
-- Name: usuario fk_usuario_role; Type: FK CONSTRAINT; Schema: usuario; Owner: -
--

ALTER TABLE ONLY usuario.usuario
    ADD CONSTRAINT fk_usuario_role FOREIGN KEY (usua_role_id) REFERENCES usuario.role(role_id);


--
-- PostgreSQL database dump complete
--



-- ---------- DATOS INICIALES ----------
-- usuario.role (3 filas)
INSERT INTO usuario.role (role_id, role_nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'Administrador');
INSERT INTO usuario.role (role_id, role_nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'Encargado');
INSERT INTO usuario.role (role_id, role_nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'Usuario');

-- adopciones.especie (3 filas)
INSERT INTO adopciones.especie (espe_id, espe_nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'Perro');
INSERT INTO adopciones.especie (espe_id, espe_nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'Gato');
INSERT INTO adopciones.especie (espe_id, espe_nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'Otros');

-- adopciones.raza (11 filas)
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Labrador clásico');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (2, 1, 'Pastor Aleman');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (3, 1, 'Golden Retriever');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (4, 1, 'Bulldog Frances');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (5, 1, 'Criollo');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (6, 2, 'Siames');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (7, 2, 'Persa');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (8, 2, 'Angora');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (9, 2, 'Criollo');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (10, 3, 'Conejo Cabeza de Leon');
INSERT INTO adopciones.raza (raza_id, raza_espe_id, raza_nombre) OVERRIDING SYSTEM VALUE VALUES (12, 1, 'Pitbull');

-- adopciones.refugio (3 filas)
INSERT INTO adopciones.refugio (refu_id, refu_nombre, refu_direccion, refu_telefono, refu_latitud, refu_longitud) OVERRIDING SYSTEM VALUE VALUES (1, 'Peluditos', 'Centro Pamplona', '3101534165', NULL, NULL);
INSERT INTO adopciones.refugio (refu_id, refu_nombre, refu_direccion, refu_telefono, refu_latitud, refu_longitud) OVERRIDING SYSTEM VALUE VALUES (2, 'Huellita animal', 'Centro Pamplona', '3202257845', NULL, NULL);
INSERT INTO adopciones.refugio (refu_id, refu_nombre, refu_direccion, refu_telefono, refu_latitud, refu_longitud) OVERRIDING SYSTEM VALUE VALUES (3, 'Mundo Animal', 'Barrio Napoleon, Toledo', '3153568956', NULL, NULL);

-- ecommerce.categoria_producto (6 filas)
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'Higiene y Estetica');
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'Alimento y Snacks');
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'Accesorios');
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (4, 'Salud y Bienestar');
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (5, 'Juguetes');
INSERT INTO ecommerce.categoria_producto (cate_id, cate_nombre) OVERRIDING SYSTEM VALUE VALUES (6, 'Ropa');

-- ecommerce.metodo_pago (4 filas)
INSERT INTO ecommerce.metodo_pago (meto_id, meto_nombre) OVERRIDING SYSTEM VALUE VALUES (1, 'Efectivo');
INSERT INTO ecommerce.metodo_pago (meto_id, meto_nombre) OVERRIDING SYSTEM VALUE VALUES (2, 'Tarjeta de Credito y Debito');
INSERT INTO ecommerce.metodo_pago (meto_id, meto_nombre) OVERRIDING SYSTEM VALUE VALUES (3, 'Apple Pay');
INSERT INTO ecommerce.metodo_pago (meto_id, meto_nombre) OVERRIDING SYSTEM VALUE VALUES (4, 'Google Pay');

-- usuario.usuario (5 filas)
INSERT INTO usuario.usuario (usua_id, usua_role_id, usua_refu_id, usua_nombre_completo, usua_email, usua_password_hash, usua_fecha_registro, usua_fecha_nacimiento, usua_telefono, usua_direccion, usua_tipo_documento, usua_numero_documento, usua_foto_url) OVERRIDING SYSTEM VALUE VALUES (1, 1, NULL, 'Carlos Andres Rojas', 'carlos.rojas@adopcommerce.com', '$2b$12$oYychwXbZeo0YRBf4I/cAepMDegr/kBGiZEhQ1ftrv/cOuU8vc0ge', '2026-01-05 08:30:00'::timestamp, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO usuario.usuario (usua_id, usua_role_id, usua_refu_id, usua_nombre_completo, usua_email, usua_password_hash, usua_fecha_registro, usua_fecha_nacimiento, usua_telefono, usua_direccion, usua_tipo_documento, usua_numero_documento, usua_foto_url) OVERRIDING SYSTEM VALUE VALUES (2, 2, 1, 'Laura Marcela Gomez', 'laura.gomez@peluditos.com', '$2b$12$ufPiRF5rVpFVrzV1LK6vEe0KPboAHHSMR8bb1zShuo.8dbEBa6.EO', '2026-01-10 09:15:00'::timestamp, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO usuario.usuario (usua_id, usua_role_id, usua_refu_id, usua_nombre_completo, usua_email, usua_password_hash, usua_fecha_registro, usua_fecha_nacimiento, usua_telefono, usua_direccion, usua_tipo_documento, usua_numero_documento, usua_foto_url) OVERRIDING SYSTEM VALUE VALUES (3, 2, 2, 'Jorge Enrique Parada', 'jorge.parada@huellita.com', '$2b$12$ufPiRF5rVpFVrzV1LK6vEe0KPboAHHSMR8bb1zShuo.8dbEBa6.EO', '2026-01-12 10:00:00'::timestamp, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO usuario.usuario (usua_id, usua_role_id, usua_refu_id, usua_nombre_completo, usua_email, usua_password_hash, usua_fecha_registro, usua_fecha_nacimiento, usua_telefono, usua_direccion, usua_tipo_documento, usua_numero_documento, usua_foto_url) OVERRIDING SYSTEM VALUE VALUES (4, 2, 3, 'Diana Patricia Suarez', 'diana.suarez@mundoanimal.com', '$2b$12$ufPiRF5rVpFVrzV1LK6vEe0KPboAHHSMR8bb1zShuo.8dbEBa6.EO', '2026-01-15 11:20:00'::timestamp, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO usuario.usuario (usua_id, usua_role_id, usua_refu_id, usua_nombre_completo, usua_email, usua_password_hash, usua_fecha_registro, usua_fecha_nacimiento, usua_telefono, usua_direccion, usua_tipo_documento, usua_numero_documento, usua_foto_url) OVERRIDING SYSTEM VALUE VALUES (5, 3, NULL, 'Andrea Carolina Mendoza', 'andrea.mendoza@gmail.com', '$2b$12$gD4ag4t1YyENdzBmZcRHmuRi7kxWySjnboFh49XIqSZhGUXTK5V6u', '2026-02-02 14:45:00'::timestamp, NULL, NULL, NULL, NULL, NULL, NULL);

-- adopciones.mascota (20 filas)
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 1, 'Max', 24, 'Perro muy jugueton y cariñoso, ideal para familias con niños.', 'Adoptado', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (2, 2, 6, 1, 'Luna', 12, 'Gata tranquila, le gusta dormir al sol. Esterilizada.', 'Adoptado', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (3, 1, 5, 2, 'Rocky', 36, 'Criollo rescatado de la calle, muy leal y obediente.', 'Adoptado', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (4, 2, 9, 2, 'Mia', 6, 'Gatita curiosa y activa, con vacunas al dia.', 'En proceso', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (5, 1, 4, 3, 'Toby', 18, 'Bulldog sociable, convive bien con otros perros.', 'Adoptado', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (6, 2, 7, 3, 'Nala', 30, 'Gata persa de pelo largo, requiere cepillado frecuente.', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (7, 3, 10, 1, 'Coco', 10, 'Conejo docil, acostumbrado a ser cargado.', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (8, 1, 2, 2, 'Bruno', 48, 'Pastor aleman adulto, entrenado, necesita espacio amplio.', 'En proceso', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (9, 2, 8, 3, 'Simba', 8, 'Gatito angora muy cariñoso y ronroneador.', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (22, 1, 1, 1, 'Mascota1', 2, 'Descripcion de prueba 1', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (23, 1, 2, 2, 'Mascota2', 3, 'Descripcion de prueba 2', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (24, 1, 3, 3, 'Mascota3', 4, 'Descripcion de prueba 3', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (25, 1, 4, 1, 'Mascota4', 5, 'Descripcion de prueba 4', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (26, 1, 5, 2, 'Mascota5', 6, 'Descripcion de prueba 5', 'En proceso', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (27, 2, 6, 3, 'Mascota6', 7, 'Descripcion de prueba 6', 'En proceso', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (31, 3, 10, 1, 'Mascota10', 11, 'Descripcion de prueba 10', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (32, 1, 1, 2, 'Mascota11', 12, 'Descripcion de prueba 11', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (33, 1, 2, 3, 'Mascota12', 13, 'Descripcion de prueba 12', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (34, 1, 3, 1, 'Mascota13', 14, 'Descripcion de prueba 13', 'Disponible', NULL);
INSERT INTO adopciones.mascota (masc_id, masc_espe_id, masc_raza_id, masc_refu_id, masc_nombre, masc_edad_en_meses, masc_descripcion, masc_estado_adopcion, masc_imagen_url) OVERRIDING SYSTEM VALUE VALUES (35, 1, 4, 2, 'Mascota14', 15, 'Descripcion de prueba 14', 'Disponible', NULL);

-- ecommerce.producto (20 filas)
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Shampoo antipulgas 500ml', 'Shampoo con extracto de avena, elimina pulgas y garrapatas.', 28000.00, 40, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (2, 1, 'Cepillo deslanador', 'Cepillo para retirar pelo muerto en perros y gatos.', 22000.00, 30, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (3, 2, 'Concentrado perro adulto 15kg', 'Alimento balanceado para perros adultos de raza mediana.', 185000.00, 25, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (4, 2, 'Alimento gato adulto 7kg', 'Alimento con salmon para gatos adultos.', 120000.00, 20, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (5, 2, 'Snacks dentales x10', 'Premios que ayudan a la limpieza dental.', 15000.00, 60, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (6, 3, 'Collar ajustable reflectivo', 'Collar de nylon con banda reflectiva, talla M.', 18000.00, 50, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (7, 3, 'Cama acolchada mediana', 'Cama lavable con relleno antialergico.', 95000.00, 15, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (8, 4, 'Desparasitante interno', 'Tabletas desparasitantes para perros hasta 20kg.', 32000.00, 45, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (9, 5, 'Pelota de goma resistente', 'Pelota de caucho natural, resistente a mordidas.', 9000.00, 80, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (10, 6, 'Sueter tejido para perro', 'Sueter de lana para clima frio, talla S.', 35000.00, 25, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (11, 1, 'Producto1', 'Descripcion de prueba del producto 1', 1037.00, 1, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (12, 2, 'Producto2', 'Descripcion de prueba del producto 2', 1074.00, 2, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (13, 3, 'Producto3', 'Descripcion de prueba del producto 3', 1111.00, 3, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (14, 4, 'Producto4', 'Descripcion de prueba del producto 4', 1148.00, 4, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (15, 5, 'Producto5', 'Descripcion de prueba del producto 5', 1185.00, 5, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (16, 6, 'Producto6', 'Descripcion de prueba del producto 6', 1222.00, 6, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (17, 1, 'Producto7', 'Descripcion de prueba del producto 7', 1259.00, 7, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (18, 2, 'Producto8', 'Descripcion de prueba del producto 8', 1296.00, 8, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (19, 3, 'Producto9', 'Descripcion de prueba del producto 9', 1333.00, 9, NULL);
INSERT INTO ecommerce.producto (prod_id, prod_cate_id, prod_nombre, prod_descripcion, prod_precio, prod_stock, prod_imagen_url) OVERRIDING SYSTEM VALUE VALUES (20, 4, 'Producto10', 'Descripcion de prueba del producto 10', 1370.00, 10, NULL);

-- ---------- Alinear las secuencias de identidad con los datos insertados ----------
DO $$
DECLARE r record; v_max bigint;
BEGIN
  FOR r IN
    SELECT n.nspname AS esquema, c.relname AS tabla, a.attname AS columna
      FROM pg_attribute a
      JOIN pg_class c ON c.oid = a.attrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE a.attidentity <> '' AND n.nspname IN ('adopciones','ecommerce','usuario') AND c.relkind = 'r'
  LOOP
    EXECUTE format('SELECT COALESCE(MAX(%I), 0) FROM %I.%I', r.columna, r.esquema, r.tabla) INTO v_max;
    PERFORM setval(pg_get_serial_sequence(format('%I.%I', r.esquema, r.tabla), r.columna), GREATEST(v_max, 1), v_max > 0);
  END LOOP;
END $$;

-- Los INSERT anteriores dispararon los triggers de auditoria: se dejan (son parte de la demostracion).
