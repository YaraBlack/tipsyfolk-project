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
    def method_not_allowed(error):
        response = error.get_response()

        response.set_data(
            current_app.json.dumps(
                {"message": "This resource does not exist."}
            )
        )

        response.content_type = "application/json"
        return response

    @app.errorhandler(405)
    def method_not_allowed(error):
        response = error.get_response()

        response.set_data(
            current_app.json.dumps(
                {"message": "This endpoint only supports GET requests."}
            )
        )

        response.content_type = "application/json"
        return response

    from . import health

    app.register_blueprint(health.bp)

    return app
