"""Compra con método de pago, cancelación, notificaciones y transacciones (COMMIT / ROLLBACK).

En SQLite se prueba la versión equivalente en Python; con TEST_DATABASE_URL (PostgreSQL) se
prueban los procedimientos almacenados y triggers reales de la base de datos.
"""
import pytest

from app import models
from .conftest import EN_POSTGRES

solo_postgres = pytest.mark.skipif(not EN_POSTGRES, reason="necesita los triggers/procedimientos de PostgreSQL")


def test_metodos_de_pago(client):
    r = client.get("/compras/metodos-pago")
    assert r.status_code == 200 and {m["nombre"] for m in r.json()} >= {"Efectivo", "Tarjeta"}


def test_compra_commit_crea_orden_detalle_pago_y_descuenta_stock(client, ana, db):
    r = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 2}], "metodo_pago_id": 2}, headers=ana)
    assert r.status_code == 201, r.text
    assert float(r.json()["total"]) == 20 and r.json()["estado_pedido"] == "Pagada"
    db.expire_all()
    assert db.get(models.Producto, 1).stock == 0
    pago = db.query(models.Pago).one()
    assert float(pago.monto) == 20 and pago.metodo_pago_id == 2
    assert db.query(models.DetalleOrden).count() == 1


def test_compra_rollback_si_no_hay_stock_no_deja_nada(client, ana, db):
    r = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 3}]}, headers=ana)
    assert r.status_code == 400 and "Stock insuficiente" in r.json()["detail"]
    db.expire_all()
    assert db.get(models.Producto, 1).stock == 2
    assert db.query(models.OrdenCompra).count() == 0 and db.query(models.Pago).count() == 0


def test_compra_rollback_completo_si_un_producto_falla(client, ana, db):
    """Dos productos: el primero alcanza y el segundo no existe -> no se descuenta NADA."""
    r = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 1},
                                                 {"producto_id": 999, "cantidad": 1}]}, headers=ana)
    assert r.status_code == 404
    db.expire_all()
    assert db.get(models.Producto, 1).stock == 2 and db.query(models.OrdenCompra).count() == 0


def test_metodo_de_pago_invalido(client, ana, db):
    r = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 1}], "metodo_pago_id": 99}, headers=ana)
    assert r.status_code == 400
    db.expire_all()
    assert db.get(models.Producto, 1).stock == 2


def test_cancelar_orden_devuelve_el_stock(client, ana, db):
    oid = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 2}]}, headers=ana).json()["id"]
    r = client.post(f"/compras/{oid}/cancelar", headers=ana)
    assert r.status_code == 200 and r.json()["estado_pedido"] == "Cancelada"
    db.expire_all()
    assert db.get(models.Producto, 1).stock == 2
    assert client.post(f"/compras/{oid}/cancelar", headers=ana).status_code == 400   # ya cancelada


def test_no_se_cancela_la_orden_de_otro(client, ana, beto):
    oid = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 1}]}, headers=ana).json()["id"]
    assert client.post(f"/compras/{oid}/cancelar", headers=beto).status_code == 404


def test_ventas_no_cuentan_ordenes_canceladas(client, ana, admin):
    oid = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 2}]}, headers=ana).json()["id"]
    antes = client.get("/admin/metricas", headers=admin).json()["ventas_totales"]
    client.post(f"/compras/{oid}/cancelar", headers=ana)
    assert antes == 20 and client.get("/admin/metricas", headers=admin).json()["ventas_totales"] == 0


def test_aprobar_rechaza_las_otras_solicitudes_y_marca_adoptado(client, ana, beto, enc1, formulario, db):
    client.post("/adopciones/", json=formulario, headers=ana)
    client.post("/adopciones/", json=formulario, headers=beto)
    r = client.patch("/adopciones/1", json={"estado": "Aprobada", "comentario": "Bienvenido"}, headers=enc1)
    assert r.status_code == 200 and r.json()["estado"] == "Aprobada"
    db.expire_all()
    assert db.get(models.Mascota, 1).estado_adopcion == "Adoptado"
    assert db.get(models.SolicitudAdopcion, 2).estado == "Rechazada"
    assert client.patch("/adopciones/1", json={"estado": "Rechazada"}, headers=enc1).status_code == 400


def test_mascota_con_especie_y_raza_como_texto(client, enc1):
    r = client.post("/mascotas/", json={"nombre": "Toby", "especie": "Perro", "raza": "Criollo", "edad_meses": 12,
                                        "estado_adopcion": "Disponible", "refugio_id": 1}, headers=enc1)
    assert r.status_code == 201 and r.json()["especie"] == "Perro" and r.json()["raza"] == "Criollo"
    r2 = client.post("/mascotas/", json={"nombre": "Nina", "especie": "Conejo", "estado_adopcion": "Disponible",
                                         "refugio_id": 1}, headers=enc1)       # especie nueva
    assert r2.json()["especie"] == "Conejo"
    assert [m["nombre"] for m in client.get("/mascotas/buscar?raza=crio").json()["items"]] == ["Toby"]
    mid = r.json()["id"]
    r3 = client.patch(f"/mascotas/{mid}", json={"raza": "Labrador"}, headers=enc1)
    assert r3.json()["raza"] == "Labrador"


# ------------------------------------------------------------- solo PostgreSQL
@solo_postgres
def test_trigger_notifica_cambios_de_la_solicitud(client, ana, enc1, formulario):
    client.post("/adopciones/", json=formulario, headers=ana)
    client.patch("/adopciones/1", json={"estado": "Aprobada"}, headers=enc1)
    titulos = [n["titulo"] for n in client.get("/notificaciones/", headers=ana).json()]
    assert "Solicitud recibida" in titulos and "Solicitud aprobada" in titulos
    assert client.get("/notificaciones/no-leidas/total", headers=ana).json()["total"] == 2
    nid = client.get("/notificaciones/", headers=ana).json()[0]["id"]
    assert client.patch(f"/notificaciones/{nid}/leida", headers=ana).json()["leida"] is True
    assert client.post("/notificaciones/marcar-todas", headers=ana).status_code == 204
    assert client.get("/notificaciones/no-leidas/total", headers=ana).json()["total"] == 0


@solo_postgres
def test_trigger_notifica_el_estado_de_la_orden(client, ana):
    oid = client.post("/compras/", json={"items": [{"producto_id": 1, "cantidad": 1}]}, headers=ana).json()["id"]
    client.post(f"/compras/{oid}/cancelar", headers=ana)
    assert any("cancelada" in n["titulo"] for n in client.get("/notificaciones/", headers=ana).json())


@solo_postgres
def test_trigger_mantiene_el_total_de_la_orden(db):
    from sqlalchemy import text
    db.execute(text("INSERT INTO ecommerce.orden_compra (orde_usua_id, orde_total, orde_estado_pendiente) "
                    "VALUES (3, 0, 'Pendiente')"))
    oid = db.execute(text("SELECT max(orde_id) FROM ecommerce.orden_compra")).scalar()
    db.execute(text("INSERT INTO ecommerce.detalle_orden (deta_orde_id, deta_prod_id, deta_cantidad, deta_precio_unitario) "
                    "VALUES (:o, 1, 3, 10)"), {"o": oid})
    db.commit()
    assert float(db.execute(text("SELECT orde_total FROM ecommerce.orden_compra WHERE orde_id=:o"), {"o": oid}).scalar()) == 30


@solo_postgres
def test_check_impide_stock_negativo(db):
    from sqlalchemy import text
    from sqlalchemy.exc import IntegrityError
    with pytest.raises(IntegrityError):
        db.execute(text("UPDATE ecommerce.producto SET prod_stock = -1 WHERE prod_id = 1"))
    db.rollback()
