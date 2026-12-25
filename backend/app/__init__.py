import os
from flask import Flask, current_app


def create_app(test_config=None):
    app = Flask(__name__, instance_relative_config=True)

    app.config.from_prefixed_env()

    if test_config is None:
        app.config.from_pyfile("config.py", silent=True)
    else:
        app.config.from_mapping(test_config)

    os.makedirs(app.instance_path, exist_ok=True)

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
