from app import app
import pytest


@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as client:
        yield client


def test_home_page_status(client):
    response = client.get("/")
    assert response.status_code == 200


def test_home_shows_brand_and_pricing(client):
    response = client.get("/")
    html = response.data.decode()
    assert "Santiago's Barbershop" in html
    assert "Q50" in html
    assert "Q70" in html
    assert "Q60" in html


def test_home_shows_schedule(client):
    response = client.get("/")
    html = response.data.decode()
    assert "Sábado 20 de diciembre" in html
    assert "José Miguel" in html
    assert "Libre" in html
