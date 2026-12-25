-- Topic - Creating schemas and tables.
-- Primary resource: Belinkee module M02

/*
Why: a table is a named grid of rows and columns, and each column has a type that decides what it can hold.
These six tables are the schema used throughout the whole course — create them once now and every later 
query will have something to run against. Note: order matters because of foreign keys (REFERENCES) — a 
table that others point at, like users, must exist first. GENERATED ALWAYS AS IDENTITY auto-numbers 
the id (1, 2, 3, …); it is the modern replacement for the older "serial" type.
*/

-- Step 1 - Create the database.
CREATE DATABASE shop;

-- Step 2 - Connect to the database.

-- Step 3 - Create the users table.
CREATE TABLE users (
	id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	email 	   text NOT NULL UNIQUE,
	full_name  text,
	country    text,
	bio        text,
	is_active  boolean NOT NULL DEFAULT TRUE,
	created_at timestamptz NOT NULL DEFAULT now()
	);

-- Step 4 - Create the products table.
CREATE TABLE products (
	id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	sku      text NOT NULL UNIQUE,
	name     text NOT NULL,
	category text,
	price    numeric(10, 2) NOT NULL,
	metadata jsonb
	);

-- Step 5 - Create the orders table
CREATE TABLE orders (
	id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	USER_id    bigint NOT NULL REFERENCES users(id),
	total      numeric(10, 2) NOT NULL,
	created_at timestamptz NOT NULL DEFAULT now()
);

-- Step 6 - Create the order_items table.
CREATE TABLE order_items (
	id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	order_id   bigint NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
	product_id bigint NOT NULL REFERENCES products(id),
	quantity   integer NOT NULL CHECK (quantity > 0)
);

-- Step 7 - Create the employees table.
CREATE TABLE employees (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name       text NOT NULL,
  manager_id bigint REFERENCES employees(id)
);

-- Step 8 - Create the accounts table.
CREATE TABLE accounts (
  id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  owner   text NOT NULL,
  balance numeric(12, 2) NOT NULL DEFAULT 0
);

-- Step 9- Create a schema.
CREATE SCHEMA billing;

-- Step 10 - Create a table inside the billing schema.
CREATE TABLE billing.invoices (
    id     bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    amount numeric(10, 2) NOT NULL
);