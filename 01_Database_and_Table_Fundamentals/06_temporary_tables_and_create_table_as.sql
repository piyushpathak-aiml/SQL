-- Topic - Temporary tables and CREATE TABLE AS.
-- Primary resource: Belinkee module M02

-- Step 1 - Create a temporary table.
CREATE TEMP TABLE temp_users (
    id integer,
    name text
);

-- Step 2 - Insert data.
INSERT INTO temp_users (id, name)
VALUES
    (1, 'Alice'),
    (2, 'Bob');

-- Step 3 - View temporary table data.
SELECT * FROM temp_users;

-- Step 4 - Create a table from a query.
CREATE TABLE active_users AS
SELECT id, email, full_name
FROM users
WHERE is_active = TRUE;

-- Step 5 - View the newly created table.
SELECT * FROM active_users;