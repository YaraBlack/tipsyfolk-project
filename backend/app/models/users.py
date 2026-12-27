from ..extensions import db
from datetime import datetime
from sqlalchemy import (
    BigInteger,
    Identity,
    TEXT,
    VARCHAR,
    CHAR,
    TIMESTAMP,
    CheckConstraint,
    ForeignKey,
    func,
)
from sqlalchemy.orm import mapped_column, Mapped


class User(db.Model):
    __tablename__ = "users"
    user_id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    name: Mapped[str | None] = mapped_column(TEXT)
    surname: Mapped[str | None] = mapped_column(TEXT)
    email: Mapped[str] = mapped_column(TEXT, unique=True)
    phone: Mapped[str | None] = mapped_column(TEXT, unique=True)
    password_hash: Mapped[str | None] = mapped_column(TEXT)
    username: Mapped[str] = mapped_column(VARCHAR(32), unique=True)
    user_state: Mapped[str] = mapped_column(TEXT, server_default="active")
    country: Mapped[str | None] = mapped_column(
        CHAR(3), ForeignKey("countries.country_code", ondelete="SET NULL")
    )
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP(timezone=True), server_default=func.now()
    )
    updated_at: Mapped[datetime | None] = mapped_column(
        TIMESTAMP(timezone=True)
    )

    __table_args__ = (
        CheckConstraint("email = LOWER(email)", name="check_email"),
        CheckConstraint(
            "phone ~ '^\\+?[1-9]\\d{6,14}$'", name="check_phone_number"
        ),
        CheckConstraint(
            "username = LOWER(username)", name="check_username_lowercase"
        ),
        CheckConstraint(
            "user_state IN ('active', 'inactive', 'banned', 'deleted')",
            name="check_user_state",
        ),
    )
