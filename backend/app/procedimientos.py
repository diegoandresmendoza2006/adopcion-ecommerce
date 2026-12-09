"""Acceso a los procedimientos almacenados (COMMIT/ROLLBACK dentro de PostgreSQL).

En PostgreSQL se llaman con CALL desde una conexión en AUTOCOMMIT (los
procedimientos hacen su propio COMMIT/ROLLBACK y no pueden ir dentro de una
transacción abierta). En otros motores (las pruebas rápidas con SQLite) se usa
una versión equivalente escrita con el ORM, para que la lógica sea la misma.
"""
import json
from datetime import datetime
from decimal import Decimal

from sqlalchemy import text
from sqlalchemy.orm import Session

from . import models


class ErrorNegocio(Exception):
    """Regla de negocio incumplida; el mensaje se muestra a quien usa la app."""

    def __init__(self, mensaje: str, codigo: int = 400):
        super().__init__(mensaje)
        self.mensaje = mensaje
        self.codigo = codigo


def _es_postgres(db: Session) -> bool:
    return db.get_bind().dialect.name == "postgresql"


def _llamar(db: Session, sentencia: str, params: dict):
    """Ejecuta un CALL en autocommit y devuelve la fila de salida (parámetros INOUT)."""
    with db.get_bind().connect().execution_options(isolation_level="AUTOCOMMIT") as conn:
        fila = conn.execute(text(sentencia), params).fetchone()
    db.expire_all()   # los objetos que la sesión ya cargó quedaron desactualizados
    return fila


# --------------------------------------------------------------- compra
def registrar_compra(db: Session, usuario_id: int, metodo_pago_id: int, cantidades: dict) -> int:
    """Crea la orden con sus detalles y su pago, y descuenta el stock. Devuelve orden_id."""
    if _es_postgres(db):
        items = json.dumps([{"producto_id": k, "cantidad": v} for k, v in cantidades.items()])
        fila = _llamar(db,
                       "CALL ecommerce.sp_registrar_compra(:u, :m, CAST(:items AS jsonb), "
                       "CAST(NULL AS integer), CAST(NULL AS text))",
                       {"u": usuario_id, "m": metodo_pago_id, "items": items})
        orden_id, error = fila[0], fila[1]
        if error:
            raise ErrorNegocio(error, 404 if "no existe" in error else 400)
        return orden_id

    # --- versión equivalente con el ORM (SQLite en pruebas) ---
    if not db.get(models.MetodoPago, metodo_pago_id):
        raise ErrorNegocio("Metodo de pago no valido")
    productos = (db.query(models.Producto).filter(models.Producto.id.in_(cantidades.keys())).all())
    por_id = {p.id: p for p in productos}
    total = Decimal("0")
    for producto_id, cantidad in cantidades.items():
        p = por_id.get(producto_id)
        if not p:
            raise ErrorNegocio(f"El producto {producto_id} no existe", 404)
        if p.stock < cantidad:
            raise ErrorNegocio(f'Stock insuficiente para "{p.nombre}" (quedan {p.stock})')
        total += Decimal(str(p.precio)) * cantidad
    try:
        orden = models.OrdenCompra(usuario_id=usuario_id, total=total, estado_pedido="Pendiente")
        db.add(orden)
        db.flush()
        for producto_id, cantidad in cantidades.items():
            p = por_id[producto_id]
            db.add(models.DetalleOrden(orden_id=orden.id, producto_id=p.id, cantidad=cantidad,
                                       precio_unitario=p.precio))
            p.stock -= cantidad
        db.add(models.Pago(orden_id=orden.id, monto=total, metodo_pago_id=metodo_pago_id))
        db.query(models.SeleccionProducto).filter(
            models.SeleccionProducto.usuario_id == usuario_id,
            models.SeleccionProducto.tipo_lista == "Carrito").delete(synchronize_session=False)
        db.commit()
        return orden.id
    except Exception:
        db.rollback()
        raise


def cancelar_orden(db: Session, orden_id: int) -> None:
    if _es_postgres(db):
        fila = _llamar(db, "CALL ecommerce.sp_cancelar_orden(:o, CAST(NULL AS text))", {"o": orden_id})
        if fila[0]:
            raise ErrorNegocio(fila[0], 404 if "no existe" in fila[0] else 400)
        return
    orden = db.get(models.OrdenCompra, orden_id)
    if not orden:
        raise ErrorNegocio(f"La orden {orden_id} no existe", 404)
    if orden.estado_pedido != "Pendiente":
        raise ErrorNegocio(f"Solo se puede cancelar un pedido pendiente (estado actual: {orden.estado_pedido})")
    for d in db.query(models.DetalleOrden).filter(models.DetalleOrden.orden_id == orden_id).all():
        p = db.get(models.Producto, d.producto_id)
        if p:
            p.stock += d.cantidad
    orden.estado_pedido = "Cancelada"
    db.commit()


TRANSICIONES_ORDEN = {("Pendiente", "Pagada"), ("Pagada", "Enviada"), ("Enviada", "Entregada")}


def cambiar_estado_orden(db: Session, orden_id: int, nuevo_estado: str) -> None:
    """Pendiente -> Pagada (confirmación) -> Enviada -> Entregada. Notifica al cliente (trigger)."""
    if _es_postgres(db):
        fila = _llamar(db, "CALL ecommerce.sp_cambiar_estado_orden(:o, :e, CAST(NULL AS text))",
                       {"o": orden_id, "e": nuevo_estado})
        if fila[0]:
            raise ErrorNegocio(fila[0], 404 if "no existe" in fila[0] else 400)
        return
    orden = db.get(models.OrdenCompra, orden_id)
    if not orden:
        raise ErrorNegocio(f"La orden {orden_id} no existe", 404)
    if (orden.estado_pedido, nuevo_estado) not in TRANSICIONES_ORDEN:
        raise ErrorNegocio(f"Cambio de estado no permitido: {orden.estado_pedido} -> {nuevo_estado}")
    orden.estado_pedido = nuevo_estado
    db.commit()


# ------------------------------------------------------------ solicitud
def resolver_solicitud(db: Session, solicitud_id: int, resuelto_por: int, estado: str,
                       comentario: str | None) -> None:
    """Aprueba o rechaza una solicitud (estado = 'Aprobada' | 'Rechazada')."""
    if _es_postgres(db):
        fila = _llamar(db,
                       "CALL adopciones.sp_resolver_solicitud(:s, :r, :e, :c, CAST(NULL AS text))",
                       {"s": solicitud_id, "r": resuelto_por, "e": estado, "c": comentario})
        if fila[0]:
            raise ErrorNegocio(fila[0], 404 if "no existe" in fila[0] else 400)
        return

    if estado not in ("Aprobada", "Rechazada"):
        raise ErrorNegocio(f"Estado no valido: {estado}")
    s = db.get(models.SolicitudAdopcion, solicitud_id)
    if not s:
        raise ErrorNegocio(f"La solicitud {solicitud_id} no existe", 404)
    if s.estado != "Pendiente":
        raise ErrorNegocio(f"La solicitud ya fue resuelta ({s.estado})")
    m = db.get(models.Mascota, s.mascota_id)
    if estado == "Aprobada" and m.estado_adopcion == "Adoptado":
        raise ErrorNegocio("La mascota ya fue adoptada")
    ahora = datetime.now()
    s.estado, s.comentario_encargado, s.fecha_respuesta, s.resuelto_por_id = estado, comentario, ahora, resuelto_por
    if estado == "Aprobada":
        m.estado_adopcion = "Adoptado"
        for otra in (db.query(models.SolicitudAdopcion)
                     .filter(models.SolicitudAdopcion.mascota_id == m.id,
                             models.SolicitudAdopcion.id != s.id,
                             models.SolicitudAdopcion.estado == "Pendiente").all()):
            otra.estado = "Rechazada"
            otra.fecha_respuesta = ahora
            otra.comentario_encargado = "La mascota fue adoptada por otra solicitud."
            otra.resuelto_por_id = resuelto_por
    else:
        hay_pendientes = (db.query(models.SolicitudAdopcion)
                          .filter(models.SolicitudAdopcion.mascota_id == m.id,
                                  models.SolicitudAdopcion.id != s.id,
                                  models.SolicitudAdopcion.estado == "Pendiente").count())
        if not hay_pendientes and m.estado_adopcion == "En proceso":
            m.estado_adopcion = "Disponible"
    db.commit()
