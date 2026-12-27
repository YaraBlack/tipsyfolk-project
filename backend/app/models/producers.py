from ..extensions import db
from datetime import datetime
from sqlalchemy import (
    BigInteger,
    Identity,
    CHAR,
    SmallInteger,
    TEXT,
    ForeignKey,
    TIMESTAMP,
    func,
    UniqueConstraint,
)
from sqlalchemy.orm import mapped_column, Mapped


class Producer(db.Model):
    __tablename__ = "producers"
    producer_id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    name: Mapped[str] = mapped_column(unique=True)
    country_of_origin: Mapped[str | None] = mapped_column(
        CHAR(3), ForeignKey("countries.country_code", ondelete="SET NULL")
    )
    description: Mapped[str | None] = mapped_column(TEXT)
    establishment_year: Mapped[int | None] = mapped_column(SmallInteger)
    created_at: Mapped[datetime] = mapped_column(
        TIMESTAMP(timezone=True), server_default=func.now()
    )
    updated_at: Mapped[datetime | None] = mapped_column(
        TIMESTAMP(timezone=True)
    )

    __table_args__ = (
        UniqueConstraint(
            "name",
            "country_of_origin",
            name="unique_name_and_country_of_origin",
        ),
    )
