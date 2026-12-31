"""Add archiving function and trigger for reviews

Revision ID: 85c215d7969b
Revises: 83f33ff15fc1
Create Date: 2026-12-31 15:45:53.614543

"""

from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision = "85c215d7969b"
down_revision = "83f33ff15fc1"
branch_labels = None
depends_on = None


def upgrade():
    op.execute("""
CREATE OR REPLACE FUNCTION archive_deleted_review()
RETURNS TRIGGER
AS
$$
BEGIN

    INSERT INTO deleted_records (
        original_table, original_id, data
    )
    VALUES ( 
        'reviews', OLD.review_id::text, to_jsonb(OLD)
    );

    RETURN OLD;
END;
$$
LANGUAGE plpgsql;
""")
    op.execute("""
CREATE TRIGGER after_delete_review_trigger
AFTER DELETE ON reviews
FOR EACH ROW
EXECUTE FUNCTION archive_deleted_review();
""")


def downgrade():
    op.execute("""
DROP TRIGGER IF EXISTS after_delete_review_trigger
ON reviews;              
""")
    op.execute("""
DROP FUNCTION IF EXISTS archive_deleted_review();
""")
