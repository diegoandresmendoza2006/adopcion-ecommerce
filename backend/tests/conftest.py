"""Configuración de las pruebas.

Por defecto las pruebas NO tocan tu PostgreSQL: usan una base SQLite temporal que imita los
tres esquemas (adopciones, ecommerce, usuario). Cada prueba empieza con datos limpios.

Ejecutar (desde la carpeta backend, con el venv activo):
    pip install -r requirements-dev.txt
    pytest -v

Modo PostgreSQL (prueba también los procedimientos almacenados y los triggers). Usa una base de
PRUEBAS (restaurada del .backup + 01_extension_app.sql), NUNCA la de producción: se vacía en cada prueba.
    set TEST_DATABASE_URL=postgresql+psycopg://usuario:clave@localhost:5432/adopcion_test   (Windows)
    pytest -v
"""
import os
import sys
import tempfile

# Variables de entorno ANTES de importar la app (security.py y database.py las leen al importarse)
_tmp = tempfile.mkdtemp()
EN_POSTGRES = bool(os.getenv("TEST_DATABASE_URL"))
os.environ["DATABASE_URL"] = os.getenv("TEST_DATABASE_URL") or f"sqlite:///{_tmp}/main.db"
os.environ["SECRET_KEY"] = "clave-solo-para-pruebas-0123456789"
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import event

from app import database, models, security
from app.main import app


if not EN_POSTGRES:
    @event.listens_for(database.engine, "connect")
    def _adjuntar_esquemas(conexion, _):
        # SQLite no tiene esquemas: cada uno se simula con un archivo adjunto
        for esquema in ("adopciones", "ecommerce", "usuario"):
            conexion.execute(f"ATTACH DATABASE '{_tmp}/{esquema}.db' AS {esquema}")
else:
    @event.listens_for(database.engine, "before_cursor_execute", retval=True)
    def _permitir_ids_explicitos(conn, cursor, statement, parameters, context, executemany):
        # Las PK de la base son GENERATED ALWAYS; las pruebas siembran ids fijos
        if statement.lstrip().upper().startswith("INSERT INTO") and ") VALUES (" in statement:
            statement = statement.replace(") VALUES (", ") OVERRIDING SYSTEM VALUE VALUES (", 1)
        return statement, parameters


def _vaciar_y_reiniciar_postgres():
    from sqlalchemy import text
    tablas = [t for t in database.Base.metadata.sorted_tables if t.name != "v_auditoria"]
    with database.engine.begin() as c:
        c.execute(text("TRUNCATE " + ", ".join(f'{t.schema}."{t.name}"' for t in tablas) + " CASCADE"))
        # también las tablas aud_* (las llenan los triggers al sembrar datos)
        aud = c.execute(text("SELECT schemaname || '.' || tablename FROM pg_tables WHERE tablename LIKE 'aud\\_%'")).scalars().all()
        c.execute(text("TRUNCATE " + ", ".join(aud)))


def _alinear_secuencias_postgres():
    from sqlalchemy import text
    with database.engine.begin() as c:
        for t in database.Base.metadata.sorted_tables:
            pk = list(t.primary_key.columns)
            if t.name == "v_auditoria" or len(pk) != 1:
                continue
            col = pk[0].name
            c.execute(text(
                f"SELECT setval(pg_get_serial_sequence('{t.schema}.{t.name}', '{col}'), "
                f"COALESCE((SELECT MAX({col}) FROM {t.schema}.{t.name}), 0) + 1, false)"))


CLAVE = "Clave#Segura9"
_HASH = security.hash_password(CLAVE)   # se calcula una sola vez (bcrypt es lento a propósito)

# id -> (rol, refugio)
USUARIOS = {
    1: ("admin", 1, None),
    2: ("enc1", 2, 1),     # encargado del refugio 1
    3: ("ana", 3, None),
    4: ("beto", 3, None),
    5: ("enc2", 2, 2),     # encargado del refugio 2
}


@pytest.fixture()
def db():
    if EN_POSTGRES:
        _vaciar_y_reiniciar_postgres()
    else:
        database.Base.metadata.drop_all(database.engine)
        database.Base.metadata.create_all(database.engine)
    sesion = database.SessionLocal()
    sesion.add_all([models.Rol(id=1, nombre="Administrador"), models.Rol(id=2, nombre="Encargado"),
                    models.Rol(id=3, nombre="Usuario"),
                    models.Refugio(id=1, nombre="Refugio Uno"), models.Refugio(id=2, nombre="Refugio Dos"),
                    models.Especie(id=1, nombre="Perro"), models.Especie(id=2, nombre="Gato"),
                    models.MetodoPago(id=1, nombre="Efectivo"), models.MetodoPago(id=2, nombre="Tarjeta")])
    sesion.commit()
    sesion.add_all([
        models.Usuario(id=i, nombre_completo=f"{nombre.capitalize()} Prueba", email=f"{nombre}@correo.com",
                       password_hash=_HASH, rol_id=rol, refugio_id=refugio)
        for i, (nombre, rol, refugio) in USUARIOS.items()
    ])
    sesion.add_all([
        models.Mascota(id=1, nombre="Rex", especie_id=1, estado_adopcion="Disponible", refugio_id=1),
        models.Mascota(id=2, nombre="Misi", especie_id=2, estado_adopcion="Disponible", refugio_id=2),
        models.CategoriaProducto(id=1, nombre="Alimento"),
    ])
    sesion.commit()
    sesion.add(models.Producto(id=1, nombre="Croquetas", precio=10, stock=2, categoria_id=1))
    sesion.commit()
    if EN_POSTGRES:
        _alinear_secuencias_postgres()
    yield sesion
    sesion.close()


@pytest.fixture()
def client(db):
    return TestClient(app)


def _cabecera(usuario_id: int) -> dict:
    _, rol, _ = USUARIOS[usuario_id]
    token = security.create_access_token({"usuario_id": usuario_id, "rol_id": rol})
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture()
def admin():
    return _cabecera(1)


@pytest.fixture()
def enc1():
    return _cabecera(2)


@pytest.fixture()
def enc2():
    return _cabecera(5)


@pytest.fixture()
def ana():
    return _cabecera(3)


@pytest.fixture()
def beto():
    return _cabecera(4)


@pytest.fixture()
def formulario():
    """Un formulario de adopción válido; cada prueba cambia solo el campo que quiere probar."""
    return dict(
        mascota_id=1,
        nombre_contacto="Ana Prueba", fecha_nacimiento="1995-04-10", telefono="3001234567",
        email_contacto="ana@correo.com", direccion="Calle 1 # 2-3", tipo_vivienda="Arrendada",
        vivienda_permite_mascotas=True, tiene_patio=True, tiene_cercas=False, personas_hogar=3,
        tuvo_mascotas=True, mascotas_vacunadas=True, mascotas_esterilizadas=False,
        horas_solo=6, responsable_viajes="Mi mamá", motivo="Quiero compañía",
    )
