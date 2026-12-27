from ..extensions import db
from datetime import datetime
from sqlalchemy import (
    BigInteger,
    Identity,
    TEXT,
    VARCHAR,
    TIMESTAMP,
    func,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import mapped_column, Mapped


class DeletedRecord(db.Model):
    __tablename__ = "deleted_records"

    deleted_record_id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    deleted_at: Mapped[datetime] = mapped_column(
        TIMESTAMP(timezone=True), server_default=func.now()
    )
    restored_at: Mapped[datetime | None] = mapped_column(
        TIMESTAMP(timezone=True)
    )
    original_table: Mapped[str] = mapped_column(VARCHAR(150))
    original_id: Mapped[str] = mapped_column(TEXT)
    restored_id: Mapped[str | None] = mapped_column(TEXT)
    data: Mapped[dict] = mapped_column(JSONB)
