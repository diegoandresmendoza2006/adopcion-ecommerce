"""Notificaciones del usuario. Las crean los triggers de la base de datos
(cuando cambia el estado de una solicitud de adopción o de un pedido)."""
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from sqlalchemy.orm import Session
from .. import models, schemas, security
from ..database import get_db
from ..paginacion import paginar

router = APIRouter(prefix="/notificaciones", tags=["Notificaciones"])


@router.get("/", response_model=List[schemas.NotificacionOut])
def mis_notificaciones(response: Response, solo_no_leidas: bool = Query(False),
                       pagina: Optional[int] = Query(None, ge=1), por_pagina: int = Query(20, ge=1, le=100),
                       db: Session = Depends(get_db), usuario: models.Usuario = Depends(security.get_current_user)):
    N = models.Notificacion
    consulta = db.query(N).filter(N.usuario_id == usuario.id)
    if solo_no_leidas:
        consulta = consulta.filter(N.leida.is_(False))
    return paginar(consulta.order_by(N.id.desc()), response, pagina, por_pagina)


@router.get("/no-leidas/total")
def total_no_leidas(db: Session = Depends(get_db), usuario: models.Usuario = Depends(security.get_current_user)):
    N = models.Notificacion
    return {"total": db.query(N).filter(N.usuario_id == usuario.id, N.leida.is_(False)).count()}


@router.patch("/{notificacion_id}/leida", response_model=schemas.NotificacionOut)
def marcar_leida(notificacion_id: int, db: Session = Depends(get_db),
                 usuario: models.Usuario = Depends(security.get_current_user)):
    n = db.query(models.Notificacion).filter(models.Notificacion.id == notificacion_id,
                                             models.Notificacion.usuario_id == usuario.id).first()
    if not n:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="La notificación no existe")
    n.leida = True
    db.commit()
    db.refresh(n)
    return n


@router.post("/marcar-todas", status_code=status.HTTP_204_NO_CONTENT)
def marcar_todas(db: Session = Depends(get_db), usuario: models.Usuario = Depends(security.get_current_user)):
    N = models.Notificacion
    db.query(N).filter(N.usuario_id == usuario.id, N.leida.is_(False)).update({N.leida: True})
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
