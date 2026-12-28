from ..extensions import db
from decimal import Decimal, InvalidOperation
from datetime import datetime
from sqlalchemy import (
    BigInteger,
    Numeric,
    Identity,
    Text,
    TIMESTAMP,
    func,
    CheckConstraint,
)
from sqlalchemy.orm import mapped_column, Mapped, validates


class Beverage(db.Model):
    __tablename__ = "beverages"

    beverage_id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    name: Mapped[str] = mapped_column(Text)
    alcohol_content_percentage: Mapped[Decimal] = mapped_column(Numeric(4, 1))
    avg_rating: Mapped[Decimal | None] = mapped_column(Numeric(3, 2))
    description: Mapped[str | None] = mapped_column(Text)
    ingredients: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP(timezone=True), server_default=func.now()
    )
    updated_at: Mapped[datetime | None] = mapped_column(
        TIMESTAMP(timezone=True)
    )

    __table_args__ = (
        CheckConstraint(
            "alcohol_content_percentage >= 0 AND "
            "alcohol_content_percentage <= 100",
            name="check_alcohol_content_percentage",
        ),
        CheckConstraint(
            "avg_rating >= 0.0 AND avg_rating <= 5.0", name="check_rating"
        ),
    )

    @validates("alcohol_content_percentage")
    def validate_alcohol_content_percentage(self, key, value):
        try:
            value = Decimal(str(value))
        except InvalidOperation:
            raise ValueError("Invalid decimal value.")

        if not value.is_finite():
            raise ValueError("Value must be finite.")

        if value < 0 or value > Decimal("100.0"):
            raise ValueError("Value must be between 0 and 100.0.")

        rounded = value.quantize(Decimal("0.1"))

        if rounded != value:
            raise ValueError("Value must fit NUMERIC(4,1).")

        return value
