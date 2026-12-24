def test_backend_health(client):
    response = client.get("/health")
    assert response.json == {"message": "ok"}
    assert response.status_code == 200
