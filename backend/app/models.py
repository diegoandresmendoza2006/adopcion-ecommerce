"""Modelos ORM de Paws&Shop.

La base de datos usa tres esquemas (adopciones, ecommerce, usuario), nombres de
tabla en singular y columnas con prefijo de 4 letras (masc_, usua_, ...).
Para no cambiar la API ni la app, cada atributo conserva su nombre de siempre
(id, nombre, email...) y se enlaza a su columna real con Column("nombre_real", ...).
"""
from sqlalchemy import (Column, Integer, String, Text, ForeignKey, Numeric, TIMESTAMP, JSON,
                        Boolean, Date, Float, UniqueConstraint, select)
from sqlalchemy.orm import column_property, deferred
from sqlalchemy.sql import func
from .database import Base

ADOP = {"schema": "adopciones"}
ECOM = {"schema": "ecommerce"}
USER = {"schema": "usuario"}


# ---------------------------------------------------------------- usuario
class Rol(Base):
    __tablename__ = "role"
    __table_args__ = USER
    id = Column("role_id", Integer, primary_key=True)
    nombre = Column("role_nombre", String(50), nullable=False)


class Usuario(Base):
    __tablename__ = "usuario"
    # Mismo correo permitido con dos roles distintos (cuenta de usuario y de encargado)
    __table_args__ = (UniqueConstraint("usua_email", "usua_role_id", name="uq_usuario_email_rol"), USER)
    id = Column("usua_id", Integer, primary_key=True)
    nombre_completo = Column("usua_nombre_completo", String(100), nullable=False)
    email = Column("usua_email", String(100), nullable=False)
    password_hash = Column("usua_password_hash", String(225), nullable=False)
    rol_id = Column("usua_role_id", Integer, ForeignKey("usuario.role.role_id"), nullable=False)
    refugio_id = Column("usua_refu_id", Integer, ForeignKey("adopciones.refugio.refu_id"))
    fecha_registro = Column("usua_fecha_registro", TIMESTAMP, server_default=func.now())
    fecha_nacimiento = Column("usua_fecha_nacimiento", Date)
    telefono = Column("usua_telefono", String(30))
    direccion = Column("usua_direccion", String(255))
    tipo_documento = Column("usua_tipo_documento", String(5))
    numero_documento = Column("usua_numero_documento", String(20))
    foto_url = Column("usua_foto_url", Text)


class Notificacion(Base):
    __tablename__ = "notificacion"
    __table_args__ = USER
    id = Column("noti_id", Integer, primary_key=True)
    usuario_id = Column("noti_usua_id", Integer, ForeignKey("usuario.usuario.usua_id"), nullable=False)
    titulo = Column("noti_titulo", String(100), nullable=False)
    mensaje = Column("noti_mensaje", Text)
    leida = Column("noti_leida", Boolean, nullable=False, server_default="false")
    fecha_creacion = Column("noti_fecha_creacion", TIMESTAMP, server_default=func.now())


class Auditoria(Base):
    """Vista usuario.v_auditoria: une las 16 tablas aud_* (solo lectura)."""
    __tablename__ = "v_auditoria"
    __table_args__ = USER
    tabla_afectada = Column(String(50), primary_key=True)
    nombre_usuario = Column(String(100), primary_key=True)
    operacion = Column(String(1), primary_key=True)
    fecha_operacion = Column(TIMESTAMP, primary_key=True)
    detalle_cambios = deferred(Column(JSON))   # pesado: no se carga salvo que se pida


# -------------------------------------------------------------- adopciones
class Refugio(Base):
    __tablename__ = "refugio"
    __table_args__ = ADOP
    id = Column("refu_id", Integer, primary_key=True)
    nombre = Column("refu_nombre", String(100), nullable=False)
    direccion = Column("refu_direccion", String(255))
    telefono = Column("refu_telefono", String(20))
    latitud = Column("refu_latitud", Float)
    longitud = Column("refu_longitud", Float)


class Especie(Base):
    __tablename__ = "especie"
    __table_args__ = ADOP
    id = Column("espe_id", Integer, primary_key=True)
    nombre = Column("espe_nombre", String(50), nullable=False)


class Raza(Base):
    __tablename__ = "raza"
    __table_args__ = ADOP
    id = Column("raza_id", Integer, primary_key=True)
    especie_id = Column("raza_espe_id", Integer, ForeignKey("adopciones.especie.espe_id"), nullable=False)
    nombre = Column("raza_nombre", String(100), nullable=False)


class Mascota(Base):
    __tablename__ = "mascota"
    __table_args__ = ADOP
    id = Column("masc_id", Integer, primary_key=True)
    nombre = Column("masc_nombre", String(100), nullable=False)
    especie_id = Column("masc_espe_id", Integer, ForeignKey("adopciones.especie.espe_id"))
    raza_id = Column("masc_raza_id", Integer, ForeignKey("adopciones.raza.raza_id"))
    refugio_id = Column("masc_refu_id", Integer, ForeignKey("adopciones.refugio.refu_id"), nullable=False)
    edad_meses = Column("masc_edad_en_meses", Integer)
    descripcion = Column("masc_descripcion", Text)
    estado_adopcion = Column("masc_estado_adopcion", String(50), nullable=False)
    imagen_url = Column("masc_imagen_url", Text)
    # La API sigue hablando de especie/raza como texto: se leen con una subconsulta
    # y se escriben con obtener_o_crear_especie / obtener_o_crear_raza (ver abajo).
    especie = column_property(
        select(Especie.nombre).where(Especie.id == especie_id).correlate_except(Especie).scalar_subquery())
    raza = column_property(
        select(Raza.nombre).where(Raza.id == raza_id).correlate_except(Raza).scalar_subquery())


def obtener_o_crear_especie(db, nombre):
    """Devuelve el id de la especie con ese nombre; la crea si no existe."""
    nombre = (nombre or "").strip()
    if not nombre:
        return None
    esp = db.query(Especie).filter(func.lower(Especie.nombre) == nombre.lower()).first()
    if not esp:
        esp = Especie(nombre=nombre)
        db.add(esp)
        db.flush()
    return esp.id


def obtener_o_crear_raza(db, nombre, especie_id):
    """Devuelve el id de la raza (de esa especie); la crea si no existe."""
    nombre = (nombre or "").strip()
    if not nombre or especie_id is None:
        return None
    raza = (db.query(Raza).filter(func.lower(Raza.nombre) == nombre.lower(), Raza.especie_id == especie_id)
            .first())
    if not raza:
        raza = Raza(nombre=nombre, especie_id=especie_id)
        db.add(raza)
        db.flush()
    return raza.id


class FavoritoMascota(Base):
    __tablename__ = "favorito_mascota"
    __table_args__ = ADOP
    usuario_id = Column("favo_usua_id", Integer, ForeignKey("usuario.usuario.usua_id", ondelete="CASCADE"),
                        primary_key=True)
    mascota_id = Column("favo_masc_id", Integer, ForeignKey("adopciones.mascota.masc_id", ondelete="CASCADE"),
                        primary_key=True)
    fecha = Column("favo_fecha", TIMESTAMP, server_default=func.now())


class SolicitudAdopcion(Base):
    __tablename__ = "solicitud_adopcion"
    __table_args__ = ADOP
    id = Column("soli_id", Integer, primary_key=True)
    usuario_id = Column("soli_usua_id", Integer, ForeignKey("usuario.usuario.usua_id"), nullable=False)
    mascota_id = Column("soli_masc_id", Integer, ForeignKey("adopciones.mascota.masc_id"), nullable=False)
    estado = Column("soli_estado", String(50), nullable=False)
    fecha_solicitud = Column("soli_fecha_solicitud", TIMESTAMP, server_default=func.now())
    # Formulario de adopción
    nombre_contacto = Column("soli_nombre_contacto", String(150))
    fecha_nacimiento = Column("soli_fecha_nacimiento", Date)
    telefono = Column("soli_telefono", String(30))
    email_contacto = Column("soli_email_contacto", String(100))
    direccion = Column("soli_direccion", String(255))
    tipo_vivienda = Column("soli_tipo_vivienda", String(50))
    vivienda_permite_mascotas = Column("soli_vivienda_permite_mascotas", Boolean)
    tiene_patio = Column("soli_tiene_patio", Boolean)
    tiene_cercas = Column("soli_tiene_cercas", Boolean)
    personas_hogar = Column("soli_personas_hogar", Integer)
    tuvo_mascotas = Column("soli_tuvo_mascotas", Boolean)
    mascotas_vacunadas = Column("soli_mascotas_vacunadas", Boolean)
    mascotas_esterilizadas = Column("soli_mascotas_esterilizadas", Boolean)
    horas_solo = Column("soli_horas_solo", Integer)
    responsable_viajes = Column("soli_responsable_viajes", Text)
    motivo = Column("soli_motivo", Text)
    # Respuesta del encargado
    comentario_encargado = Column("soli_comentario_encargado", Text)
    fecha_respuesta = Column("soli_fecha_respuesta", TIMESTAMP)
    resuelto_por_id = Column("soli_resuelto_por_id", Integer,
                             ForeignKey("usuario.usuario.usua_id", ondelete="SET NULL"), nullable=True)


class SeguimientoAdopcion(Base):
    __tablename__ = "seguimiento_adopcion"
    __table_args__ = ADOP
    id = Column("segu_id", Integer, primary_key=True)
    solicitud_id = Column("segu_soli_id", Integer, ForeignKey("adopciones.solicitud_adopcion.soli_id"),
                          nullable=False)
    fecha_reporte = Column("segu_fecha_reporte", TIMESTAMP, server_default=func.now())
    estado_salud = Column("segu_estado_salud", String(50), nullable=False)
    observaciones_texto = Column("segu_observacion", Text)


# --------------------------------------------------------------- ecommerce
class CategoriaProducto(Base):
    __tablename__ = "categoria_producto"
    __table_args__ = ECOM
    id = Column("cate_id", Integer, primary_key=True)
    nombre = Column("cate_nombre", String(100), nullable=False)


class Producto(Base):
    __tablename__ = "producto"
    __table_args__ = ECOM
    id = Column("prod_id", Integer, primary_key=True)
    categoria_id = Column("prod_cate_id", Integer, ForeignKey("ecommerce.categoria_producto.cate_id"),
                          nullable=False)
    nombre = Column("prod_nombre", String(100), nullable=False)
    descripcion = Column("prod_descripcion", Text)
    precio = Column("prod_precio", Numeric(10, 2), nullable=False)
    stock = Column("prod_stock", Integer, nullable=False)
    imagen_url = Column("prod_imagen_url", Text)


class SeleccionProducto(Base):
    __tablename__ = "seleccion_producto"
    __table_args__ = ECOM
    id = Column("sele_id", Integer, primary_key=True)
    usuario_id = Column("sele_usua_id", Integer, ForeignKey("usuario.usuario.usua_id"), nullable=False)
    producto_id = Column("sele_prod_id", Integer, ForeignKey("ecommerce.producto.prod_id"), nullable=False)
    tipo_lista = Column("sele_tipo_lista", String(20), nullable=False)
    cantidad = Column("sele_cantidad", Integer, nullable=False)


class MetodoPago(Base):
    __tablename__ = "metodo_pago"
    __table_args__ = ECOM
    id = Column("meto_id", Integer, primary_key=True)
    nombre = Column("meto_nombre", String(50), nullable=False)


class OrdenCompra(Base):
    __tablename__ = "orden_compra"
    __table_args__ = ECOM
    id = Column("orde_id", Integer, primary_key=True)
    usuario_id = Column("orde_usua_id", Integer, ForeignKey("usuario.usuario.usua_id"), nullable=False)
    total = Column("orde_total", Numeric(10, 2), nullable=False)
    estado_pedido = Column("orde_estado_pendiente", String(50), nullable=False)
    fecha_compra = Column("orde_fecha_compra", TIMESTAMP, server_default=func.now())


class DetalleOrden(Base):
    __tablename__ = "detalle_orden"
    __table_args__ = ECOM
    id = Column("deta_id", Integer, primary_key=True)
    orden_id = Column("deta_orde_id", Integer, ForeignKey("ecommerce.orden_compra.orde_id"), nullable=False)
    producto_id = Column("deta_prod_id", Integer, ForeignKey("ecommerce.producto.prod_id"), nullable=False)
    cantidad = Column("deta_cantidad", Integer, nullable=False)
    precio_unitario = Column("deta_precio_unitario", Numeric(10, 2), nullable=False)


class Pago(Base):
    __tablename__ = "pago"
    __table_args__ = ECOM
    id = Column("pago_id", Integer, primary_key=True)
    orden_id = Column("pago_orde_id", Integer, ForeignKey("ecommerce.orden_compra.orde_id"), nullable=False)
    monto = Column("pago_monto", Numeric(10, 2), nullable=False)
    fecha_pago = Column("pago_fecha_pago", TIMESTAMP, server_default=func.now())
    metodo_pago_id = Column("pago_meto_id", Integer, ForeignKey("ecommerce.metodo_pago.meto_id"), nullable=False)
