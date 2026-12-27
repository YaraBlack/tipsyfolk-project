def test_resource_does_not_exist(client):
    response = client.get("/test404")
    assert response.status_code == 404
    assert response.json == {"error": "Resource does not exist."}
    assert response.headers.get("Content-Type") == "application/json"


def test_health_post_not_allowed(client):
    response = client.post("/health/live", json={})
    assert response.status_code == 405
    assert response.json == {"error": "Method not allowed."}
    assert "GET" in response.headers.get("Allow")
    assert "OPTIONS" in response.headers.get("Allow")
    assert "HEAD" in response.headers.get("Allow")
    assert response.headers.get("Content-Type") == "application/json"


def test_health_put_not_allowed(client):
    response = client.put("/health/live", json={})
    assert response.status_code == 405
    assert response.json == {"error": "Method not allowed."}
    assert "GET" in response.headers.get("Allow")
    assert "OPTIONS" in response.headers.get("Allow")
    assert "HEAD" in response.headers.get("Allow")
    assert response.headers.get("Content-Type") == "application/json"


def test_health_patch_not_allowed(client):
    response = client.patch("/health/live", json={})
    assert response.status_code == 405
    assert response.json == {"error": "Method not allowed."}
    assert "GET" in response.headers.get("Allow")
    assert "OPTIONS" in response.headers.get("Allow")
    assert "HEAD" in response.headers.get("Allow")
    assert response.headers.get("Content-Type") == "application/json"


def test_health_delete_not_allowed(client):
    response = client.delete("/health/live", json={})
    assert response.status_code == 405
    assert response.json == {"error": "Method not allowed."}
    assert "GET" in response.headers.get("Allow")
    assert "OPTIONS" in response.headers.get("Allow")
    assert "HEAD" in response.headers.get("Allow")
    assert response.headers.get("Content-Type") == "application/json"
