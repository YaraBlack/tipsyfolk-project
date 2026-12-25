import os
from pathlib import Path
from sqlalchemy import URL


def read_secret(name):
    path = os.getenv(f"{name}_FILE")
    if path:
        return Path(path).read_text().strip()
    return os.environ[name]


class Config:
    SECRET_KEY = read_secret("FLASK_SECRET_KEY")
    DB_USER = read_secret("POSTGRES_USER")
    DB_PASSWORD = read_secret("POSTGRES_PASSWORD")
    DB_NAME = read_secret("POSTGRES_DB")
    DB_HOST = read_secret("DB_HOST")
    DB_PORT = read_secret("DB_PORT")
    SQLALCHEMY_DATABASE_URI = URL.create(
        drivername="postgresql+psycopg",
        username=DB_USER,
        password=DB_PASSWORD,
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
    )
    SQLALCHEMY_ECHO = 1
