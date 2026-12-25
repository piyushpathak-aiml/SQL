-- Topic - PostgreSQL data types and default values.
-- Primary resource: Belinkee module M02

/*
Why: choosing the right data type helps maintain data
accuracy and makes queries easier to work with.
*/

CREATE TABLE data_type_examples (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Numbers
    age        integer,
    price      numeric(10, 2),
    rating     real,

    -- Text
    code       varchar(20),
    bio        text,

    -- Boolean
    is_admin   boolean DEFAULT FALSE,

    -- Dates and times
    born_on    date,
    created_at timestamptz DEFAULT now(),

    -- Structured data
    tags       text[],
    metadata   jsonb,
    public_id  uuid
);