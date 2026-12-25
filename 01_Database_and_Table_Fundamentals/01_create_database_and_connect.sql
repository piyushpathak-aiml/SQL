-- Topic - Creating and connecting the database.
-- Primary resource: Belinkee module M01


-- Step 1 - Create the database.
CREATE DATABASE collegedb;

-- Step 2 - Connect to the database.

-- Step 3 - Check the current database.
SELECT CURRENT_DATABASE();

-- Step 4 - Check the current user.
SELECT CURRENT_USER;

-- Step 5 - Check the current schema.
SELECT CURRENT_SCHEMA();

-- Step 6 - Check the postgreSQL server version.
SELECT VERSION();

-- Step 7 - Check the current connection details.
SELECT
    CURRENT_DATABASE() AS database_name,
    CURRENT_USER AS connected_user,
    CURRENT_SCHEMA() AS current_schema,
    VERSION() AS postgresql_version;