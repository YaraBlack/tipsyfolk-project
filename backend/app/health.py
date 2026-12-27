from flask import Blueprint, jsonify
from sqlalchemy import text
from app import db

bp = Blueprint("health", __name__, url_prefix="/health")


# refactor it into 2 endpoints
@bp.route("/live", methods=["GET"])
def health_backend():
    return (
        jsonify(
            {
                "status": "healthy",
            }
        ),
        200,
    )


@bp.route("/db", methods=["GET"])
def health_db():
    database_status = None
    db_status_code = None
    try:
        db.session.execute(text("SELECT 1"))
        database_status = "healthy"
        db_status_code = 200
    except:
        database_status = "unhealthy"
        db_status_code = 503

    return (
        jsonify(
            {
                "message": database_status,
            },
        ),
        db_status_code,
    )
