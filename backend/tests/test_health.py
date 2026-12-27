def test_backend_health(client):
    response = client.get("/health/live")
    assert response.json == {"status": "healthy"}
    assert response.status_code == 200


def test_db_health(client):
    response = client.get("health/db")
    assert response.json == {"status": "healthy"}
    assert response.status_code == 200
