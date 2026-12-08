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
    """El cliente cancela su propio pedido (si aún no fue enviado); el stock se devuelve."""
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