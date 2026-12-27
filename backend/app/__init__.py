import os
from flask import Flask, current_app
from .extensions import db
from . import models
from dotenv import load_dotenv

load_dotenv(".env.dev")


def create_app(test_config=None):
    from .config import Config

    app = Flask(__name__, instance_relative_config=True)

    app.config.from_object(Config)

    if test_config:
        app.config.from_mapping(test_config)

    os.makedirs(app.instance_path, exist_ok=True)

    db.init_app(app)

    with app.app_context():
        db.drop_all()  # it's ok to keep in dev until I add Alembic migrations
        db.create_all()

    @app.errorhandler(404)
    def resourse_does_not_exist(error):
        response = error.get_response()

        response.set_data(
            current_app.json.dumps({"error": "Resource does not exist."})
        )

        response.content_type = "application/json"
        return response

    @app.errorhandler(405)
    def method_not_allowed(error):
        response = error.get_response()

        response.set_data(
            current_app.json.dumps({"error": "Method not allowed."})
        )

        response.content_type = "application/json"
        return response

    from . import health

    app.register_blueprint(health.bp)

    return app
