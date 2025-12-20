from app import app, obtener_agenda, ESTADOS
import pytest


@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client


def test_home_page_status(client):
    response = client.get('/')
    assert response.status_code == 200


def test_home_page_content(client):
    response = client.get('/')
    assert b"Santiago's Barbershop" in response.data
    assert b"Corte de cabello" in response.data


def test_reservar_y_cancelar_slot(client):
    dia = '2024-12-20'
    hora = '10:00'

    reservar = client.post('/reserva', data={
        'dia': dia,
        'hora': hora,
        'accion': 'reservar',
        'cliente': 'Jose Miguel',
        'servicio': 'Corte + Barba'
    }, follow_redirects=True)
    assert b"Reserva confirmada" in reservar.data

    agenda = obtener_agenda(dia)
    slot = next(s for s in agenda if s['hora'] == hora)
    assert slot['estado'] == ESTADOS['RESERVADO']

    cancelar = client.post('/reserva', data={
        'dia': dia,
        'hora': hora,
        'accion': 'cancelar'
    }, follow_redirects=True)
    assert b"Se liber\xc3\xb3 el horario" in cancelar.data

    agenda = obtener_agenda(dia)
    slot = next(s for s in agenda if s['hora'] == hora)
    assert slot['estado'] == ESTADOS['DISPONIBLE']
