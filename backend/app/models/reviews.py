from ..extensions import db
from decimal import Decimal, InvalidOperation
from datetime import datetime
from sqlalchemy import (
    BigInteger,
    Identity,
    ForeignKey,
    TEXT,
    Numeric,
    TIMESTAMP,
    func,
    CheckConstraint,
    UniqueConstraint,
)
from sqlalchemy.orm import mapped_column, Mapped, validates


class Review(db.Model):
    __tablename__ = "reviews"
    review_id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    user_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey("users.user_id", ondelete="CASCADE")
    )
    beverage_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey("beverages.beverage_id", ondelete="CASCADE")
    )
    heading: Mapped[str | None] = mapped_column(TEXT)
    content: Mapped[str | None] = mapped_column(TEXT)
    beverage_rating: Mapped[Decimal] = mapped_column(Numeric(3, 2))
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP(timezone=True), server_default=func.now()
    )
    updated_at: Mapped[datetime | None] = mapped_column(
        TIMESTAMP(timezone=True)
    )

    __table_args__ = (
        CheckConstraint(
            "beverage_rating % 0.25 = 0 AND "
            "beverage_rating >= 0 AND beverage_rating <= 5",
            name="check_beverage_rating",
        ),
        UniqueConstraint(
            "user_id", "beverage_id", name="unique_user_beverage"
        ),
    )

    @validates("beverage_rating")
    def validate_beverage_rating(self, key, value):
        try:
            value = Decimal(str(value))
        except InvalidOperation:
            raise ValueError("Invalid decimal value.")

        if not value.is_finite():
            raise ValueError("Value must be finite.")

        if value < 0 or value > Decimal("5.00"):
            raise ValueError("Value must be between 0 and 5.")

        if value % Decimal("0.25") != 0:
            raise ValueError("Value must use steps of 0.25.")

        return value
