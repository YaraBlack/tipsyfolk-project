CREATE TABLE countries (
    country_code char(3) PRIMARY KEY CHECK (country_code ~ '^\d{3}$'),
    country_name varchar(100) UNIQUE NOT NULL
);

CREATE TABLE users (
    user_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text DEFAULT NULL,
    surname text DEFAULT NULL,
    email text UNIQUE CHECK (email = LOWER(email)),
    phone text UNIQUE DEFAULT NULL CHECK (phone ~ '^\+?[1-9]\d{6,14}$'),
    password_hash text DEFAULT NULL,
    username varchar(32) UNIQUE NOT NULL CHECK (username = LOWER(username)), -- add regex
    user_state text NOT NULL DEFAULT 'active' CHECK (user_state IN ('active', 'inactive', 'banned', 'deleted')),
    country char(3) DEFAULT NULL REFERENCES countries (country_code) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT NOW(),
    updated_at timestamptz DEFAULT NULL
);

CREATE TABLE beverages (
    beverage_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    alcohol_content_percentage numeric (4,1) NOT NULL CHECK (alcohol_content_percentage >= 0 AND alcohol_content_percentage <= 100),
    CHECK (
        (NOT is_alcohol AND alcohol_content_percentage < 1)
        OR
        (is_alcohol AND alcohol_content_percentage >= 1)
    ),
    avg_rating numeric (3, 2) DEFAULT NULL CHECK (avg_rating >= 0.0 AND avg_rating <= 5.0),
    description text DEFAULT NULL,
    ingredients text DEFAULT NULL,
    created_at timestamptz NOT NULL DEFAULT NOW(),
    updated_at timestamptz DEFAULT NULL
);

CREATE TABLE reviews (
    review_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id bigint NOT NULL REFERENCES users (user_id) ON DELETE CASCADE,
    beverage_id bigint NOT NULL REFERENCES beverages (beverage_id) ON DELETE CASCADE,
    UNIQUE (user_id, beverage_id), 
    heading text DEFAULT NULL,
    content text DEFAULT NULL,
    beverage_rating numeric (3, 2) NOT NULL CHECK (beverage_rating % 0.25 = 0 AND beverage_rating >= 0 AND beverage_rating <= 5),
    created_at timestamptz NOT NULL DEFAULT NOW(),
    updated_at timestamptz DEFAULT NULL

);

CREATE TABLE producers (
    producer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text UNIQUE NOT NULL,
    country_of_origin char(3) REFERENCES countries (country_code) ON DELETE SET NULL,
    description text DEFAULT NULL,
    establishment_year smallint DEFAULT NULL,
    created_at timestamptz NOT NULL DEFAULT NOW(),
    updated_at timestamptz DEFAULT NULL,
    UNIQUE(name, country_of_origin)
);

CREATE TABLE beverages_producers (
    beverage_id bigint REFERENCES beverages (beverage_id) ON DELETE CASCADE,
    producer_id bigint REFERENCES producers (producer_id) ON DELETE CASCADE,
    PRIMARY KEY (beverage_id, producer_id)
);

CREATE TABLE deleted_records (
    deleted_record_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    deleted_at timestamptz NOT NULL DEFAULT NOW(),
    restored_at timestamptz DEFAULT NULL,
    original_table varchar(150) NOT NULL,
    original_id text NOT NULL, -- for different types of keys (bigint, uuid, composite keys) 
    restored_id text DEFAULT NULL,
    data jsonb NOT NULL
);

-- Deletion function for reviews table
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

-- Trigger
CREATE TRIGGER after_delete_review_trigger
AFTER DELETE ON reviews
FOR EACH ROW
EXECUTE FUNCTION archive_deleted_review();