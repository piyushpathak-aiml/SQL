-- Topic - Identity columns and sequences.
-- Primary resource: Belinkee module M02

-- Step 1 - Create a table with an identity column.
CREATE TABLE identity_examples (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL
);

-- Step 2 - Insert rows without specifying the ID.
INSERT INTO identity_examples (name)
VALUES
    ('Alice'),
    ('Bob'),
    ('Charlie');

-- Step 3 - View automatically generated IDs.
SELECT * FROM identity_examples;

-- Step 4 - Inspect the identity sequence.
SELECT pg_get_serial_sequence(
    'identity_examples',
    'id'
);

-- Step 5 - Remove the practice table.
DROP TABLE identity_examples;