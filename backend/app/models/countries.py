from ..extensions import db
from sqlalchemy import CHAR, VARCHAR, CheckConstraint
from sqlalchemy.orm import mapped_column, Mapped


class Country(db.Model):
    __tablename__ = "countries"
    country_code: Mapped[str] = mapped_column(CHAR(3), primary_key=True)
    country_name: Mapped[str] = mapped_column(VARCHAR(100), unique=True)

    __table_args__ = (
        CheckConstraint(
            "country_code ~'^[0-9]{3}$'", name="check_country_code_format"
        ),
    )
