import os
import pytest
from dotenv import load_dotenv

load_dotenv(".env.test")

from app import create_app
from app.config import Config

assert Config.DB_NAME.endswith("_test"), "Not a test database!"


@pytest.fixture
def app():
    app = create_app({"TESTING": True})
    yield app


@pytest.fixture
def client(app):
    return app.test_client()
