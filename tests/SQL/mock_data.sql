-- Mock data for the beverages/reviews schema
-- Run after creating the tables. Intended for an empty database.
-- Identity columns are omitted so PostgreSQL generates their values.

BEGIN;

-- Countries: ISO  3166-1 numeric codes (stored as three-character strings).
INSERT INTO countries (country_code, country_name) VALUES
    ('024', 'Angola'),
    ('032', 'Argentina'),
    ('036', 'Australia'),
    ('076', 'Brazil'),
    ('124', 'Canada'),
    ('250', 'France'),
    ('276', 'Germany'),
    ('392', 'Japan'),
    ('578', 'Norway'),
    ('840', 'United States');

-- Users: password_hash is NULL in this fixture.
INSERT INTO users
    (name, surname, email, phone, password_hash, nickname, user_state, country, created_at, updated_at)
VALUES
    ('Alice',   'Morgan',  'alice.morgan@example.test',   '+14165550101', NULL, 'alice_m',   'active',   '124', '2026-01-05 09:15:00+00', NULL),
    ('Bjørn',   'Hansen',  'bjorn.hansen@example.test',   '+4791550102',  NULL, 'bjornh',    'active',   '578', '2026-01-07 12:30:00+00', NULL),
    ('Camila',  'Silva',   'camila.silva@example.test',   '+55115550103', NULL, 'camilas',   'active',   '076', '2026-01-09 16:45:00+00', NULL),
    ('Daniel',  'Weber',   'daniel.weber@example.test',   '+49151550104', NULL, 'danielw',   'inactive', '276', '2026-01-12 08:00:00+00', '2026-03-01 10:00:00+00'),
    ('Emiko',   'Sato',    'emiko.sato@example.test',     '+81905550105', NULL, 'emikos',    'active',   '392', '2026-01-14 11:20:00+00', NULL),
    ('François','Martin',  'francois.martin@example.test','+33612550106', NULL, 'francoism', 'active',   '250', '2026-01-18 14:10:00+00', NULL),
    ('Grace',   'Taylor',  'grace.taylor@example.test',   '+61415550107', NULL, 'gracet',    'banned',   '036', '2026-01-20 17:55:00+00', '2026-04-02 07:30:00+00'),
    ('Hugo',    'Costa',   'hugo.costa@example.test',     '+244923550108',NULL, 'hugoc',     'active',   '024', '2026-01-22 07:40:00+00', NULL);

-- Beverages.
INSERT INTO beverages
    (name, is_alcohol, alcohol_content_percentage, avg_rating, description, ingredients, created_at, updated_at)
VALUES
    ('Fjordside Pilsner',       TRUE,  4.7, 4.25, 'A crisp, light-bodied lager with a dry finish.', 'Water, barley malt, hops, yeast', '2026-02-01 10:00:00+00', NULL),
    ('Midnight Stout',          TRUE,  6.2, 4.50, 'A dark stout with roasted malt and coffee notes.', 'Water, barley malt, roasted barley, hops, yeast', '2026-02-02 10:00:00+00', NULL),
    ('Citrus Grove IPA',        TRUE,  5.8, 4.00, 'A hop-forward IPA with bright citrus aroma.', 'Water, malted barley, hops, yeast, orange peel', '2026-02-03 10:00:00+00', NULL),
    ('Cloudberry Sparkling',    TRUE,  4.0, 3.75, 'A sparkling fruit drink with cloudberry character.', 'Water, cloudberry juice, sugar, yeast', '2026-02-04 10:00:00+00', NULL),
    ('Classic Ginger Beer',     FALSE, 0.0, 4.00, 'A spicy, refreshing non-alcoholic ginger drink.', 'Carbonated water, ginger, sugar, lemon juice', '2026-02-05 10:00:00+00', NULL),
    ('Matcha Oat Latte',        FALSE, 0.0, 4.50, 'A smooth oat-based latte with earthy matcha.', 'Oat milk, matcha green tea, water', '2026-02-06 10:00:00+00', NULL),
    ('Alpine Tonic',            FALSE, 0.0, 3.50, 'A dry tonic water with subtle herbal bitterness.', 'Carbonated water, quinine, citrus oils, sugar', '2026-02-07 10:00:00+00', NULL),
    ('Mango Lassi',             FALSE, 0.0, 4.75, 'A creamy mango yoghurt drink.', 'Yoghurt, mango, water, cardamom', '2026-02-08 10:00:00+00', NULL),
    ('Belgian Dubbel',          TRUE,  7.1, 4.25, 'A malt-rich ale with caramel and dried-fruit notes.', 'Water, barley malt, candi sugar, hops, yeast', '2026-02-09 10:00:00+00', NULL),
    ('Sakura Rice Lager',       TRUE,  5.0, 3.75, 'A delicate lager brewed with rice for a clean finish.', 'Water, rice, barley malt, hops, yeast', '2026-02-10 10:00:00+00', NULL);

-- Producers.
INSERT INTO producers
    (name, country_of_origin, description, establishment_year, created_at, updated_at)
VALUES
    ('North Cape Brewing', '578', 'Independent brewery focused on modern Nordic beer.', 2012, '2026-02-11 09:00:00+00', NULL),
    ('Black Lantern Works', '276', 'Small-batch producer of dark and malt-forward ales.', 1998, '2026-02-11 09:10:00+00', NULL),
    ('Citrus Coast Brewing', '076', 'Craft brewery known for aromatic hop-forward releases.', 2016, '2026-02-11 09:20:00+00', NULL),
    ('Cloudberry Cellars', '024', 'Producer of fruit-based sparkling beverages.', 2008, '2026-02-11 09:30:00+00', NULL),
    ('Bright Root Drinks', '124', 'Non-alcoholic drinks made with familiar ingredients.', 2020, '2026-02-11 09:40:00+00', NULL),
    ('Green Whisk Company', '392', 'Tea and matcha beverage producer.', 1985, '2026-02-11 09:50:00+00', NULL),
    ('Alpine Botanicals', '250', 'Tonic and botanical soft-drink maker.', 1974, '2026-02-11 10:00:00+00', NULL),
    ('Golden Orchard Foods', '036', 'Fruit and yoghurt beverage producer.', 2001, '2026-02-11 10:10:00+00', NULL);

-- Reviews. The joins resolve generated IDs by unique user nickname and beverage name.
INSERT INTO reviews
    (user_id, beverage_id, heading, content, beverage_rating, created_at, updated_at)
SELECT u.user_id, b.beverage_id, v.heading, v.content, v.rating, v.created_at::timestamptz, NULL
FROM (VALUES
    ('alice_m',   'Fjordside Pilsner',    'Easy-drinking lager',    'Clean malt profile and a pleasantly crisp finish.', 4.50, '2026-03-01 12:00:00+00'),
    ('alice_m',   'Classic Ginger Beer',  'Good ginger kick',       'Noticeable ginger heat without being too sweet.',    4.25, '2026-03-02 12:00:00+00'),
    ('bjornh',    'Midnight Stout',       'Excellent winter stout', 'Roast, coffee and a thick but balanced body.',        4.75, '2026-03-03 12:00:00+00'),
    ('bjornh',    'Alpine Tonic',         'A little too bitter',    'Works well as a mixer, but I would not drink it alone.',3.25,'2026-03-04 12:00:00+00'),
    ('camilas',   'Citrus Grove IPA',     'Lovely citrus aroma',    'Fresh citrus on the nose with a firm hop finish.',    4.50, '2026-03-05 12:00:00+00'),
    ('camilas',   'Mango Lassi',          'Creamy and refreshing',  'Good mango flavour and a nice touch of cardamom.',    4.75, '2026-03-06 12:00:00+00'),
    ('danielw',   'Belgian Dubbel',       'Rich and warming',       'Caramel and dried fruit stand out; best served slowly.',4.25,'2026-03-07 12:00:00+00'),
    ('emikos',    'Sakura Rice Lager',    'Very delicate',          'Light body and a clean finish. Subtle but enjoyable.',4.00, '2026-03-08 12:00:00+00'),
    ('francoism', 'Matcha Oat Latte',     'Smooth matcha drink',    'The oat milk softens the matcha without hiding it.',   4.50, '2026-03-09 12:00:00+00'),
    ('hugoc',     'Cloudberry Sparkling', 'Interesting fruit note', 'Tart and aromatic, with lively carbonation.',        4.00, '2026-03-10 12:00:00+00'),
    ('gracet',    'Fjordside Pilsner',    'A solid pilsner',        'Refreshing, though I would prefer a slightly stronger hop character.',3.75,'2026-03-11 12:00:00+00'),
    ('alice_m',   'Mango Lassi',          'Great afternoon drink', 'Balanced sweetness and a pleasantly thick texture.',  4.50, '2026-03-12 12:00:00+00')
) AS v(nickname, beverage_name, heading, content, rating, created_at)
JOIN users u ON u.nickname = v.nickname
JOIN beverages b ON b.name = v.beverage_name;

-- Many-to-many links between beverages and their producers.
INSERT INTO beverages_producers (beverage_id, producer_id)
SELECT b.beverage_id, p.producer_id
FROM (VALUES
    ('Fjordside Pilsner',    'North Cape Brewing'),
    ('Midnight Stout',       'Black Lantern Works'),
    ('Citrus Grove IPA',     'Citrus Coast Brewing'),
    ('Cloudberry Sparkling', 'Cloudberry Cellars'),
    ('Classic Ginger Beer',  'Bright Root Drinks'),
    ('Matcha Oat Latte',     'Green Whisk Company'),
    ('Alpine Tonic',         'Alpine Botanicals'),
    ('Mango Lassi',          'Golden Orchard Foods'),
    ('Belgian Dubbel',       'Black Lantern Works'),
    ('Sakura Rice Lager',    'Green Whisk Company'),
    ('Fjordside Pilsner',    'Citrus Coast Brewing')
) AS v(beverage_name, producer_name)
JOIN beverages b ON b.name = v.beverage_name
JOIN producers p ON p.name = v.producer_name;

-- -- Example audit/archive rows. These are illustrative snapshots, not actual deletions.
-- INSERT INTO deleted_records
--     (deleted_at, restored_at, original_table, original_id, restored_id, data)
-- VALUES
--     ('2026-04-01 10:00:00+00', NULL, 'reviews', '9001', NULL,
--      '{"review_id":9001,"user_id":2,"beverage_id":3,"heading":"Old review","content":"Archived example review","beverage_rating":3.75}'::jsonb),
--     ('2026-04-02 11:30:00+00', '2026-04-05 08:00:00+00', 'users', '9002', '9',
--      '{"user_id":9002,"name":"Iris","surname":"Example","email":"iris@example.test","nickname":"iris_example","user_state":"inactive"}'::jsonb),
--     ('2026-04-03 14:15:00+00', NULL, 'beverages', '9003', NULL,
--      '{"beverage_id":9003,"name":"Archived Lemon Soda","is_alcohol":false,"alcohol_content_percentage":0.0,"avg_rating":null}'::jsonb),
--     ('2026-04-04 09:45:00+00', NULL, 'producers', '9004', NULL,
--      '{"producer_id":9004,"name":"Sample Heritage Brewery","country_of_origin":"276","establishment_year":1950}'::jsonb),
--     ('2026-04-06 16:20:00+00', '2026-04-07 10:00:00+00', 'beverages_producers', '10:8', '10:8',
--      '{"beverage_id":10,"producer_id":8}'::jsonb);

COMMIT;
