from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from sqlalchemy.orm import Session
from typing import List
from .. import schemas
from .. import database
from .. import models
from .. import security
from .. import procedimientos
from ..paginacion import paginar

router = APIRouter(prefix="/compras", tags=["E-commerce - Compras"])



@router.post("/", status_code=status.HTTP_201_CREATED, response_model=schemas.OrdenOut)
def procesar_compra(compra: schemas.CompraCreate, db: Session = Depends(database.get_db),
                    usuario: models.Usuario = Depends(security.require_usuario)):
    # Juntar productos repetidos
    cantidades = {}
    for item in compra.items:
        cantidades[item.producto_id] = cantidades.get(item.producto_id, 0) + item.cantidad

    # Procedimiento almacenado sp_registrar_compra: valida stock, crea orden + detalles + pago y
    # descuenta el inventario en una sola transacción (COMMIT, o ROLLBACK si algo falla).
    try:
        orden_id = procedimientos.registrar_compra(db, usuario.id, compra.metodo_pago_id, cantidades)
    except procedimientos.ErrorNegocio as e:
        raise HTTPException(status_code=e.codigo, detail=e.mensaje)
    return db.query(models.OrdenCompra).filter(models.OrdenCompra.id == orden_id).one()


@router.get("/metodos-pago", response_model=List[schemas.MetodoPagoOut])
def metodos_de_pago(db: Session = Depends(database.get_db)):
    return db.query(models.MetodoPago).order_by(models.MetodoPago.id).all()


@router.post("/{orden_id}/cancelar", response_model=schemas.OrdenOut)
def cancelar_compra(orden_id: int, db: Session = Depends(database.get_db),
                    usuario: models.Usuario = Depends(security.require_usuario)):
    """El cliente cancela su propio pedido mientras siga pendiente; el stock se devuelve."""
    orden = db.query(models.OrdenCompra).filter(models.OrdenCompra.id == orden_id,
                                                models.OrdenCompra.usuario_id == usuario.id).first()
    if not orden:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="La orden no existe")
    try:
        procedimientos.cancelar_orden(db, orden_id)
    except procedimientos.ErrorNegocio as e:
        raise HTTPException(status_code=e.codigo, detail=e.mensaje)
    return db.query(models.OrdenCompra).filter(models.OrdenCompra.id == orden_id).one()


@router.get("/mis", response_model=List[schemas.OrdenOut])
def mis_compras(response: Response, pagina: Optional[int] = Query(None, ge=1), por_pagina: int = Query(20, ge=1, le=100),
                db: Session = Depends(database.get_db), usuario: models.Usuario = Depends(security.require_usuario)):
    return paginar(db.query(models.OrdenCompra)
                   .filter(models.OrdenCompra.usuario_id == usuario.id)
                   .order_by(models.OrdenCompra.id.desc()), response, pagina, por_pagina)

# ---------------------------------------------------------------- gestión (personal)
def _orden_gestion(db: Session, o: models.OrdenCompra) -> schemas.OrdenGestionOut:
    cliente = db.get(models.Usuario, o.usuario_id)
    pago = db.query(models.Pago).filter(models.Pago.orden_id == o.id).first()
    metodo = db.get(models.MetodoPago, pago.metodo_pago_id) if pago else None
    filas = (db.query(models.DetalleOrden, models.Producto)
             .join(models.Producto, models.Producto.id == models.DetalleOrden.producto_id)
             .filter(models.DetalleOrden.orden_id == o.id).all())
    return schemas.OrdenGestionOut(
        id=o.id, total=float(o.total), estado_pedido=o.estado_pedido, fecha_compra=o.fecha_compra,
        cliente_nombre=cliente.nombre_completo if cliente else "Cliente",
        metodo_pago=metodo.nombre if metodo else None,
        items=[schemas.ItemGestionOut(producto_nombre=p.nombre, cantidad=d.cantidad,
                                      precio_unitario=float(d.precio_unitario)) for d, p in filas])


@router.get("/gestion", response_model=List[schemas.OrdenGestionOut])
def pedidos_para_gestionar(estado: Optional[str] = Query(None), db: Session = Depends(database.get_db),
                           _: models.Usuario = Depends(security.require_staff)):
    """Pedidos de todos los clientes. Los ve cualquier encargado o administrador."""
    q = db.query(models.OrdenCompra)
    if estado:
        q = q.filter(models.OrdenCompra.estado_pedido == estado)
    # los pendientes primero (son los que hay que confirmar), luego los más recientes
    pedidos = q.order_by(models.OrdenCompra.id.desc()).limit(200).all()
    pedidos.sort(key=lambda o: o.estado_pedido != "Pendiente")
    return [_orden_gestion(db, o) for o in pedidos]


@router.patch("/{orden_id}/estado", response_model=schemas.OrdenGestionOut)
def cambiar_estado(orden_id: int, datos: schemas.CambioEstadoOrden, db: Session = Depends(database.get_db),
                   _: models.Usuario = Depends(security.require_staff)):
    """Confirmar (Pagada), enviar o entregar un pedido; 'Cancelada' rechaza uno pendiente."""
    try:
        if datos.estado == "Cancelada":
            procedimientos.cancelar_orden(db, orden_id)
        else:
            procedimientos.cambiar_estado_orden(db, orden_id, datos.estado)
    except procedimientos.ErrorNegocio as e:
        raise HTTPException(status_code=e.codigo, detail=e.mensaje)
    return _orden_gestion(db, db.query(models.OrdenCompra).filter(models.OrdenCompra.id == orden_id).one())
