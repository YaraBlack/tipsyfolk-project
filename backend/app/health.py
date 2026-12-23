from flask import Blueprint, request

bp = Blueprint("health", __name__, url_prefix="/health")


@bp.route("/", methods=["GET"])
def health():
    if request.method != "GET":
        return {"message": "This endpoint only supports GET requests."}, 405
    else:
        return {"message": "ok"}, 200
