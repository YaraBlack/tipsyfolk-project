from ..extensions import db

beverage_producer = db.Table(
    "beverages_producers",
    db.Column(
        "beverage_id",
        db.BigInteger,
        db.ForeignKey("beverages.beverage_id", ondelete="CASCADE"),
        primary_key=True,
    ),
    db.Column(
        "producer_id",
        db.BigInteger,
        db.ForeignKey("producers.producer_id", ondelete="CASCADE"),
        primary_key=True,
    ),
)
