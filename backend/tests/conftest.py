import os
import pytest
from dotenv import load_dotenv

load_dotenv(".env.test")

from app import create_app
from app.config import Config
from app.extensions import db

assert Config.DB_NAME.endswith("_test"), "Not a test database!"


@pytest.fixture
def app():
    app = create_app({"TESTING": True})

    with app.app_context():
        db.drop_all()
        db.create_all()

    yield app

    with app.app_context():
        db.session.remove()
        db.drop_all()

    return


@pytest.fixture
def client(app):
    return app.test_client()
