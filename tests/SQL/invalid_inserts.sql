-- 1. users (phone should fail)

INSERT INTO users (
    name,
    surname,
    email,
    phone,
    password_hash,
    nickname,
    user_state,
    country
)
VALUES (
    'John',
    'Doe',
    'qwerty@mail.com',
    '+47 34 55 12 12',
    'terterdfgdfg345345',
    'qwertynick',
    'active',
    '030'
);

-- 2. users (country should fail)

INSERT INTO users (
    name,
    surname,
    email,
    phone,
    password_hash,
    nickname,
    user_state,
    country
)
VALUES (
    'John',
    'Doe',
    'qwerty@mail.com',
    '5555555',
    'terterdfgdfg345345',
    'qwertynick',
    'active',
    'FRA'
);

-- 3. users (user_state should fail)

INSERT INTO users (
    name,
    surname,
    email,
    phone,
    password_hash,
    nickname,
    user_state,
    country
)
VALUES (
    'John',
    'Doe',
    'qwerty@mail.com',
    '5555555',
    'terterdfgdfg345345',
    'qwertynick',
    'proactive',
    '030'
);

-- 4. beverages (rating should fail)

INSERT INTO beverages (
    name,
    is_alcohol,
    alcohol_content_percentage,
    avg_rating
)
VALUES (
    'coffee',
    False,
    0.0,
    7.75
);

-- 5. beverages  (alcohol_content_percentage CHECK should fail)

INSERT INTO beverages (
    name,
    is_alcohol,
    alcohol_content_percentage,
    avg_rating
)
VALUES (
    'coffee',
    True,
    0.5,
    3.25
);