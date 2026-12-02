-- Check if trigger works for reviews table
DELETE FROM reviews
WHERE review_id = $review_id
RETURNING *;