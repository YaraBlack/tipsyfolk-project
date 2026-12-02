-- Existing review:
-- Alice (alice_m) has already reviewed Fjordside Pilsner.

INSERT INTO reviews (
    user_id,
    beverage_id,
    heading,
    content,
    beverage_rating
)
SELECT
    u.user_id,
    b.beverage_id,
    'Second review',
    'Trying to review the same beverage again.',
    3.50
FROM users u
CROSS JOIN beverages b
WHERE u.nickname = 'alice_m'
  AND b.name = 'Fjordside Pilsner';