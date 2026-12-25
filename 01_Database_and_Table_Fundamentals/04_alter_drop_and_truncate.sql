-- Topic - Altering, truncating and dropping tables.
-- Primary resource: Belinkee module M02

/*
ALTER TABLE changes the structure of an existing table.
TRUNCATE removes all rows but preserves the table.
DROP TABLE removes the table itself.
*/

-- Step 1 - Add a column.
ALTER TABLE users
ADD COLUMN last_login timestamptz;

-- Step 2 - Change a column constraint.
ALTER TABLE users
ALTER COLUMN full_name SET NOT NULL;

-- Step 3 - Rename a column.
ALTER TABLE users
RENAME COLUMN bio TO about;

-- Step 4 - Drop a column.
ALTER TABLE users
DROP COLUMN about;

-- Step 5 - Create a temporary practice table.
CREATE TABLE scratch (
    id integer
);

-- Step 6 - Remove all rows but keep the table.
TRUNCATE TABLE scratch;

-- Step 7 - Drop the table.
DROP TABLE scratch;

-- Step 8 - Drop a table only if it exists.
DROP TABLE IF EXISTS scratch;