# SQL Commands — Complete Learning Notes

> **Database system:** PostgreSQL  
> **Purpose:** Study notes for `02-SQL-Commands`. These notes are AI-generated learning material intended for understanding, practice, and revision.

---

## Folder Coverage

This document covers all four subfolders in this section:

1. `01-SQL-Command-Categories` — SQL command groups and their purposes.
2. `02-DDL` — Data Definition Language.
3. `03-DML` — Data Manipulation Language.
4. `04-TCL` — Transaction Control Language.

The examples use PostgreSQL syntax. Run the examples in a practice database, not in a database containing important data.

# 1. SQL Command Categories

## 1.1 What are SQL commands?

SQL commands are instructions sent to a relational database management system (RDBMS) to define database structures, store and modify data, retrieve information, control access, and manage transactions.

SQL commands are commonly grouped by what they do. The most widely used categories are:

| Category | Full form | Main purpose | Common commands |
|---|---|---|---|
| DDL | Data Definition Language | Defines or changes database structures | `CREATE`, `ALTER`, `DROP`, `TRUNCATE` |
| DML | Data Manipulation Language | Adds, changes, or removes table data | `INSERT`, `UPDATE`, `DELETE`, `MERGE` |
| DQL | Data Query Language | Retrieves data | `SELECT` |
| DCL | Data Control Language | Controls permissions and access | `GRANT`, `REVOKE` |
| TCL | Transaction Control Language | Manages transactions | `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` |

**Important classification note:** Some textbooks group `SELECT` under DML rather than listing DQL separately. Both conventions are encountered. In these notes, DQL is shown separately because it clearly identifies commands used to retrieve data.

## 1.2 DDL — Data Definition Language

DDL commands define and modify database objects such as schemas, tables, views, and indexes.

Examples:

```sql
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

ALTER TABLE departments
ADD COLUMN location VARCHAR(100);

TRUNCATE TABLE departments;

DROP TABLE departments;
```

Key idea: DDL primarily changes the **structure** or definition of database objects, rather than editing individual records.

## 1.3 DML — Data Manipulation Language

DML commands add, modify, and remove records in existing tables.

Examples:

```sql
INSERT INTO departments (department_id, department_name)
VALUES (1, 'Computer Science');

UPDATE departments
SET department_name = 'Computer Engineering'
WHERE department_id = 1;

DELETE FROM departments
WHERE department_id = 1;
```

Key idea: DML primarily changes the **data stored inside tables**.

## 1.4 DQL — Data Query Language

DQL retrieves data without changing the stored rows.

```sql
SELECT department_id, department_name
FROM departments;
```

`SELECT` can retrieve all columns, selected columns, calculated values, filtered rows, grouped results, and joined data.

## 1.5 DCL — Data Control Language

DCL commands manage database privileges.

```sql
GRANT SELECT ON departments TO analyst_user;

REVOKE SELECT ON departments FROM analyst_user;
```

In PostgreSQL, permissions can be granted to roles. A role may represent a user, a group of users, or a role used for privilege management.

## 1.6 TCL — Transaction Control Language

TCL commands control a transaction: a group of database operations treated as one logical unit.

```sql
BEGIN;

UPDATE accounts
SET balance = balance - 500
WHERE account_id = 1;

UPDATE accounts
SET balance = balance + 500
WHERE account_id = 2;

COMMIT;
```

If an operation fails and the transaction should not be kept, use `ROLLBACK` instead of `COMMIT`.

## 1.7 Quick comparison

| Question | Category |
|---|---|
| Create a new table | DDL |
| Add a new row | DML |
| Change a student's marks | DML |
| Retrieve all students | DQL |
| Give a role permission to read a table | DCL |
| Confirm a group of changes | TCL |
| Undo an uncommitted group of changes | TCL |

## 1.8 A note about PostgreSQL behaviour

Do not assume that every database product handles every command identically. SQL is a standard language, but database systems have their own syntax, features, and transaction behaviour.

PostgreSQL supports transactional execution for many DDL operations, unlike some other database systems. However, certain commands, including `CREATE DATABASE`, cannot be executed inside a transaction block. Always check the PostgreSQL-specific rules for the command being used.

---

# 2. DDL — Data Definition Language

## 2.1 What is DDL?

Data Definition Language (DDL) is the group of SQL commands used to create, change, and remove database structures.

Database structures include:

- Databases
- Schemas
- Tables
- Views
- Indexes
- Sequences
- Other database objects

DDL is concerned with the design and definition of the database.

## 2.2 CREATE

`CREATE` creates a new database object.

### Create a schema

```sql
CREATE SCHEMA college;
```

### Create a table

```sql
CREATE TABLE college.students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    age INTEGER,
    course VARCHAR(50)
);
```

Explanation:

- `CREATE TABLE` begins a table definition.
- `college.students` identifies the table `students` inside the `college` schema.
- Each line defines a column and its data type.
- `PRIMARY KEY` uniquely identifies each row.
- `NOT NULL` prevents the column from storing a null value.

### Create a table from another query

```sql
CREATE TABLE college.cse_students AS
SELECT student_id, student_name, age
FROM college.students
WHERE course = 'CSE';
```

This creates a new table using the result of a query. Do not assume that every constraint or index from the source table is copied by `CREATE TABLE AS`; define required constraints separately.

## 2.3 ALTER

`ALTER` changes the definition of an existing database object.

### Add a column

```sql
ALTER TABLE college.students
ADD COLUMN email VARCHAR(150);
```

### Change a column's data type

```sql
ALTER TABLE college.students
ALTER COLUMN age TYPE SMALLINT;
```

This succeeds only if the existing values can be converted to the new type.

### Rename a column

```sql
ALTER TABLE college.students
RENAME COLUMN student_name TO full_name;
```

### Rename a table

```sql
ALTER TABLE college.students
RENAME TO student_records;
```

### Remove a column

```sql
ALTER TABLE college.student_records
DROP COLUMN email;
```

Be careful: dropping a column removes the data stored in that column.

### Set or remove a default

```sql
ALTER TABLE college.student_records
ALTER COLUMN course SET DEFAULT 'Undeclared';

ALTER TABLE college.student_records
ALTER COLUMN course DROP DEFAULT;
```

### Add a constraint

```sql
ALTER TABLE college.student_records
ADD CONSTRAINT age_check CHECK (age >= 16);
```

### Drop a constraint

```sql
ALTER TABLE college.student_records
DROP CONSTRAINT age_check;
```

## 2.4 DROP

`DROP` removes a database object itself.

### Drop a table

```sql
DROP TABLE college.student_records;
```

### Drop a schema

```sql
DROP SCHEMA college;
```

A schema containing objects cannot normally be dropped with the default `RESTRICT` behaviour. PostgreSQL also supports `CASCADE`, which removes dependent objects:

```sql
DROP SCHEMA college CASCADE;
```

**Warning:** `CASCADE` can remove more objects than the one named directly. Inspect dependencies before using it.

### Drop only if the object exists

```sql
DROP TABLE IF EXISTS college.student_records;
```

`IF EXISTS` avoids an error when the specified object is absent. It does not make the operation reversible.

## 2.5 TRUNCATE

`TRUNCATE` removes all rows from a table while keeping the table structure.

```sql
TRUNCATE TABLE college.students;
```

The table remains, but its rows are removed.

### Restart identity values

For a table with an identity column:

```sql
TRUNCATE TABLE college.students
RESTART IDENTITY;
```

### Truncate multiple tables

```sql
TRUNCATE TABLE college.students, college.departments;
```

### RESTRICT and CASCADE

PostgreSQL can prevent truncation when another table references the target table, or cascade the truncation to referencing tables:

```sql
TRUNCATE TABLE college.departments RESTRICT;
```

```sql
TRUNCATE TABLE college.departments CASCADE;
```

Use `CASCADE` cautiously because it may truncate additional tables.

## 2.6 CREATE, ALTER, DROP, and TRUNCATE compared

| Command | What it does | Does the table structure remain? | Main effect |
|---|---|---|---|
| `CREATE` | Creates an object | Creates the structure | New object |
| `ALTER` | Changes an object's definition | Yes, with the modified definition | Structure changed |
| `DROP` | Removes an object | No | Object removed |
| `TRUNCATE` | Removes all rows | Yes | All table rows removed |

## 2.7 DELETE vs TRUNCATE vs DROP

These commands are often confused.

| Feature | `DELETE` | `TRUNCATE` | `DROP` |
|---|---|---|---|
| Category | DML | Commonly DDL | DDL |
| Removes selected rows | Yes, using `WHERE` | No | Not applicable |
| Removes all rows | Yes, without `WHERE` | Yes | Removes the table itself |
| Keeps table structure | Yes | Yes | No |
| Supports `WHERE` | Yes | No | No |
| Can reset identity values | Not automatically | With `RESTART IDENTITY` | Object is removed |
| PostgreSQL transaction support | Yes | Yes | Yes for ordinary tables |

Examples:

```sql
-- Remove only one matching row
DELETE FROM college.students
WHERE student_id = 10;

-- Remove every row, keeping the table
TRUNCATE TABLE college.students;

-- Remove the table itself
DROP TABLE college.students;
```

**Remember:** `DELETE` removes rows, `TRUNCATE` empties a table, and `DROP` removes the database object.

## 2.8 DDL safety checklist

Before executing a destructive DDL command:

1. Confirm the database and schema you are connected to.
2. Check the exact object name.
3. Inspect dependent objects and foreign-key relationships.
4. Understand whether data or only a definition will be removed.
5. Use a practice database while learning.
6. Do not add `CASCADE` merely to make an error disappear.

---

# 3. DML — Data Manipulation Language

## 3.1 What is DML?

Data Manipulation Language (DML) is used to add, modify, and remove records stored in database tables.

The main commands covered here are:

- `INSERT` — add rows.
- `UPDATE` — modify existing rows.
- `DELETE` — remove rows.
- `MERGE` — conditionally insert, update, or delete rows based on a source and target relationship (supported in modern PostgreSQL versions).

DML changes table data; it does not normally redefine the table's structure.

## 3.2 Practice table

Use this table for the examples in this section:

```sql
CREATE TABLE public.employees (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    salary NUMERIC(10, 2),
    city VARCHAR(50)
);
```

If you have already created the table, do not run the `CREATE TABLE` statement again unless you first remove or rename the existing table.

## 3.3 INSERT

`INSERT` adds one or more rows to a table.

### Insert one row

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (1, 'Aarav Shah', 'IT', 45000.00, 'Ahmedabad');
```

### Insert multiple rows

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (2, 'Meera Patel', 'HR', 40000.00, 'Vadodara'),
    (3, 'Rohan Mehta', 'Finance', 52000.00, 'Surat'),
    (4, 'Isha Desai', 'IT', 48000.00, 'Ahmedabad');
```

### Insert into selected columns

You do not have to provide every column if omitted columns allow `NULL` or have a default.

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department)
VALUES
    (5, 'Kabir Joshi', 'Marketing');
```

Here, `salary` and `city` will be `NULL` if no default is defined and the columns permit null values.

### Insert using DEFAULT

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (6, 'Anaya Rao', 'IT', DEFAULT, 'Rajkot');
```

This uses the column's default expression. If no default is defined, the default is `NULL`.

### Insert the result of a query

```sql
CREATE TABLE public.it_employee_archive (
    employee_id INTEGER,
    employee_name VARCHAR(100),
    salary NUMERIC(10, 2)
);

INSERT INTO public.it_employee_archive
    (employee_id, employee_name, salary)
SELECT employee_id, employee_name, salary
FROM public.employees
WHERE department = 'IT';
```

This is useful when copying selected data into another table with a compatible structure.

### RETURNING

PostgreSQL supports `RETURNING`, which returns values from rows affected by an `INSERT`.

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (7, 'Diya Shah', 'Design', 43000.00, 'Anand')
RETURNING *;
```

`RETURNING` is particularly useful when a generated identity value or the inserted row needs to be captured immediately.

## 3.4 UPDATE

`UPDATE` changes values in existing rows.

### Update one row

```sql
UPDATE public.employees
SET salary = 50000.00
WHERE employee_id = 1;
```

### Update multiple columns

```sql
UPDATE public.employees
SET department = 'Technology',
    city = 'Gandhinagar'
WHERE employee_id = 1;
```

### Update multiple matching rows

```sql
UPDATE public.employees
SET salary = salary * 1.10
WHERE department = 'IT';
```

This increases the salary of every employee in the IT department by 10%.

### Update using a condition

```sql
UPDATE public.employees
SET city = 'Ahmedabad'
WHERE department = 'IT'
  AND city IS NULL;
```

### UPDATE without WHERE

```sql
UPDATE public.employees
SET city = 'Ahmedabad';
```

This changes the city for **every row** in the table. It is valid SQL, but it is often an accidental and serious mistake.

### RETURNING with UPDATE

```sql
UPDATE public.employees
SET salary = salary + 2000
WHERE employee_id = 2
RETURNING employee_id, employee_name, salary;
```

## 3.5 DELETE

`DELETE` removes rows from a table.

### Delete a specific row

```sql
DELETE FROM public.employees
WHERE employee_id = 5;
```

### Delete rows matching a condition

```sql
DELETE FROM public.employees
WHERE department = 'Marketing';
```

### Delete rows using multiple conditions

```sql
DELETE FROM public.employees
WHERE city = 'Surat'
  AND salary < 50000;
```

### DELETE without WHERE

```sql
DELETE FROM public.employees;
```

This removes every row but keeps the table structure.

### RETURNING with DELETE

```sql
DELETE FROM public.employees
WHERE employee_id = 7
RETURNING *;
```

PostgreSQL returns the deleted row values.

## 3.6 MERGE

`MERGE` compares a target table with a source and performs actions based on whether rows match. It is useful for synchronising data.

Example setup:

```sql
CREATE TABLE public.employee_updates (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(100),
    department VARCHAR(50),
    salary NUMERIC(10, 2),
    city VARCHAR(50)
);

INSERT INTO public.employee_updates
VALUES
    (1, 'Aarav Shah', 'Technology', 55000.00, 'Ahmedabad'),
    (8, 'Vihaan Patel', 'Sales', 42000.00, 'Surat');
```

Example `MERGE`:

```sql
MERGE INTO public.employees AS target
USING public.employee_updates AS source
ON target.employee_id = source.employee_id

WHEN MATCHED THEN
    UPDATE SET
        employee_name = source.employee_name,
        department = source.department,
        salary = source.salary,
        city = source.city

WHEN NOT MATCHED THEN
    INSERT (employee_id, employee_name, department, salary, city)
    VALUES (
        source.employee_id,
        source.employee_name,
        source.department,
        source.salary,
        source.city
    );
```

Concept:

- `MATCHED`: a row with the same key exists in the target.
- `NOT MATCHED`: no matching target row exists.
- The action is selected according to the relevant condition.

`MERGE` is available in PostgreSQL 15 and later. Check your installed PostgreSQL version before using it. For many simple insert-or-update tasks, PostgreSQL's `INSERT ... ON CONFLICT` is another important option.

## 3.7 INSERT ... ON CONFLICT

PostgreSQL provides `ON CONFLICT` for handling unique-key or exclusion-constraint conflicts during insertion.

### Ignore a conflicting row

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (1, 'Aarav Shah', 'IT', 45000.00, 'Ahmedabad')
ON CONFLICT (employee_id) DO NOTHING;
```

If `employee_id = 1` already exists, PostgreSQL skips the conflicting insertion.

### Update when a conflict occurs

```sql
INSERT INTO public.employees
    (employee_id, employee_name, department, salary, city)
VALUES
    (1, 'Aarav Shah', 'Technology', 55000.00, 'Ahmedabad')
ON CONFLICT (employee_id)
DO UPDATE SET
    department = EXCLUDED.department,
    salary = EXCLUDED.salary,
    city = EXCLUDED.city;
```

`EXCLUDED` refers to the row proposed for insertion that caused the conflict.

## 3.8 DML command comparison

| Command | Main purpose | Example |
|---|---|---|
| `INSERT` | Add new rows | Add a new employee |
| `UPDATE` | Change existing rows | Increase an employee's salary |
| `DELETE` | Remove rows | Delete an employee record |
| `MERGE` | Apply conditional changes from a source | Synchronise employee data |

## 3.9 The importance of WHERE

A missing or incorrect `WHERE` clause can affect far more rows than intended.

Before running an `UPDATE` or `DELETE`, first run a `SELECT` with the same condition:

```sql
SELECT *
FROM public.employees
WHERE department = 'IT';
```

If the returned rows are exactly the intended rows, use the same condition in the modification statement.

For important work, use a transaction:

```sql
BEGIN;

DELETE FROM public.employees
WHERE department = 'Marketing';

-- Check the result before deciding:
SELECT *
FROM public.employees;

-- Keep the change:
COMMIT;

-- Or undo it instead of committing:
-- ROLLBACK;
```

Do not execute both `COMMIT` and `ROLLBACK` for the same completed transaction. Choose one outcome.

---

# 4. TCL — Transaction Control Language

## 4.1 What is a transaction?

A transaction is a group of database operations treated as one logical unit of work.

A transaction should either be committed as intended or rolled back when it should not be kept.

Example: transferring money between two bank accounts requires two related updates:

1. Subtract money from the sender.
2. Add the same amount to the receiver.

If only one update is kept, the data becomes incorrect. A transaction helps ensure that both operations succeed together.

## 4.2 ACID properties

Reliable relational database transactions are commonly described using ACID:

| Property | Meaning | Simple explanation |
|---|---|---|
| Atomicity | All or nothing | Either the transaction's work is kept or it is rolled back |
| Consistency | Valid state to valid state | Constraints and rules must remain satisfied |
| Isolation | Concurrent transactions are controlled | Simultaneous work should not produce unacceptable interference |
| Durability | Committed work persists | A committed transaction is designed to survive failures |

### Atomicity

If a transaction contains several operations and one fails, the transaction can be rolled back so partial changes are not retained.

### Consistency

A transaction must respect database constraints and rules, such as primary keys, foreign keys, and check constraints.

### Isolation

When multiple transactions run at the same time, the database controls how they interact. PostgreSQL supports multiple isolation levels.

### Durability

After a transaction commits successfully, PostgreSQL records the change so it is durable according to its configured durability guarantees.

## 4.3 BEGIN / START TRANSACTION

`BEGIN` starts a transaction block.

```sql
BEGIN;

UPDATE public.employees
SET salary = salary + 1000
WHERE employee_id = 1;

COMMIT;
```

PostgreSQL also accepts:

```sql
START TRANSACTION;
```

`BEGIN` is the common form used in PostgreSQL examples.

## 4.4 COMMIT

`COMMIT` successfully ends the current transaction and makes its changes permanent.

```sql
BEGIN;

UPDATE public.employees
SET salary = 60000
WHERE employee_id = 1;

COMMIT;
```

After a successful commit, the transaction is complete. A later `ROLLBACK` cannot undo that already committed transaction.

## 4.5 ROLLBACK

`ROLLBACK` cancels the current transaction and discards its uncommitted changes.

```sql
BEGIN;

UPDATE public.employees
SET salary = 999999
WHERE employee_id = 1;

ROLLBACK;
```

The salary change is undone.

`ROLLBACK` is useful when:

- A query affected the wrong rows.
- A validation check failed.
- An operation produced an unexpected result.
- A multi-step operation cannot safely be completed.

## 4.6 SAVEPOINT

A savepoint marks a position inside a transaction. You can roll back to that point without cancelling all earlier work in the transaction.

```sql
BEGIN;

UPDATE public.employees
SET salary = salary + 1000
WHERE employee_id = 1;

SAVEPOINT after_first_update;

UPDATE public.employees
SET salary = salary + 5000
WHERE employee_id = 2;

ROLLBACK TO SAVEPOINT after_first_update;

COMMIT;
```

Result:

- The first update remains part of the transaction and is committed.
- The second update is undone.
- The transaction itself is completed by `COMMIT`.

## 4.7 RELEASE SAVEPOINT

`RELEASE SAVEPOINT` removes a savepoint while keeping the transaction's changes.

```sql
BEGIN;

UPDATE public.employees
SET salary = salary + 1000
WHERE employee_id = 1;

SAVEPOINT salary_update;

UPDATE public.employees
SET salary = salary + 1000
WHERE employee_id = 2;

RELEASE SAVEPOINT salary_update;

COMMIT;
```

Releasing a savepoint does not commit the whole transaction.

## 4.8 ROLLBACK TO SAVEPOINT

This undoes work performed after a named savepoint while keeping the transaction active.

```sql
BEGIN;

UPDATE public.employees
SET salary = salary + 1000
WHERE employee_id = 1;

SAVEPOINT before_second_change;

UPDATE public.employees
SET salary = salary + 5000
WHERE employee_id = 2;

ROLLBACK TO SAVEPOINT before_second_change;

COMMIT;
```

The first update is kept; the second is undone.

## 4.9 Full transaction example: bank transfer

Create a practice table:

```sql
CREATE TABLE public.bank_accounts (
    account_id INTEGER PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance NUMERIC(12, 2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO public.bank_accounts
    (account_id, account_holder, balance)
VALUES
    (1, 'Aarav', 10000.00),
    (2, 'Meera', 5000.00);
```

Transfer 1,500 from account 1 to account 2:

```sql
BEGIN;

UPDATE public.bank_accounts
SET balance = balance - 1500
WHERE account_id = 1;

UPDATE public.bank_accounts
SET balance = balance + 1500
WHERE account_id = 2;

SELECT *
FROM public.bank_accounts
ORDER BY account_id;

COMMIT;
```

Expected balances after a successful transfer:

| Account | Balance before | Balance after |
|---|---:|---:|
| Aarav | 10,000.00 | 8,500.00 |
| Meera | 5,000.00 | 6,500.00 |

The total remains 15,000. The transaction ensures the two updates are handled as one unit.

**Real-world improvement:** A production transfer should validate that the sender exists and has sufficient funds, check that exactly one intended row was updated, and handle errors safely. The example demonstrates the transaction concept, not a complete banking implementation.

## 4.10 Autocommit

Many database clients, including graphical SQL tools, can run with autocommit enabled.

With autocommit enabled, each statement outside an explicit transaction is committed automatically when it succeeds.

For a multi-statement operation that must be treated as one unit, explicitly start a transaction with `BEGIN` and finish it with `COMMIT` or `ROLLBACK`.

Check your SQL client's transaction/autocommit setting before practising transaction control. The interface may behave differently depending on its configuration.

## 4.11 PostgreSQL transaction notes

- PostgreSQL supports explicit transactions with `BEGIN`, `COMMIT`, and `ROLLBACK`.
- A transaction remains active until it is committed or rolled back.
- If a statement fails inside a transaction, PostgreSQL marks the transaction as aborted. You generally need to roll it back before issuing further ordinary commands.
- Savepoints allow partial rollback within a transaction.
- Some commands cannot run inside a transaction block. `CREATE DATABASE` is one important example.
- DDL commands such as ordinary `CREATE TABLE`, `ALTER TABLE`, and `DROP TABLE` can generally participate in PostgreSQL transactions.
- Do not confuse a SQL client's autocommit setting with PostgreSQL's transaction capabilities.

---

# 5. Common Mistakes and Best Practices

## 5.1 Common mistakes

| Mistake | Why it is a problem | Better approach |
|---|---|---|
| Running `UPDATE` without `WHERE` | May change every row | Preview target rows with `SELECT` |
| Running `DELETE` without `WHERE` | Removes every row | Check the condition first |
| Confusing `DELETE` and `DROP` | One removes rows; the other removes the object | Identify whether rows or the structure should be removed |
| Using `TRUNCATE` when only some rows should be removed | `TRUNCATE` cannot filter with `WHERE` | Use `DELETE ... WHERE` |
| Forgetting to commit | Changes in an explicit transaction remain uncommitted | Commit when validated |
| Committing before checking results | Makes the transaction's changes final | Inspect results before `COMMIT` |
| Using `CASCADE` without checking dependencies | May remove dependent objects or rows | Inspect dependencies and use the default restrictive behaviour when possible |
| Assuming MySQL and PostgreSQL syntax is identical | Some commands and features differ | Use PostgreSQL documentation and syntax |

## 5.2 Good habits

1. Use explicit column lists in `INSERT` statements.
2. Use clear schema-qualified names when learning, such as `public.employees`.
3. Preview rows before running `UPDATE` or `DELETE`.
4. Use transactions for related operations.
5. Keep destructive commands in clearly labelled practice examples.
6. Test commands in a dedicated learning database.
7. Use constraints to protect data integrity.
8. Read the output and affected-row count after each operation.
9. Learn the behaviour of your SQL client, especially autocommit.
10. Keep PostgreSQL-specific scripts in this repository.

---

# 6. Practice Exercises

Use a separate practice database and the `employees` table from the DML section. Try each exercise yourself before looking at the hints.

## 6.1 Command categories

1. What is SQL? Why are SQL commands grouped into categories?
2. Expand DDL, DML, DQL, DCL, and TCL.
3. Which category does `CREATE TABLE` belong to?
4. Which category does `UPDATE` belong to?
5. Which category does `SELECT` belong to?
6. What is the purpose of `GRANT`?
7. Which commands are commonly used to finish or cancel a transaction?
8. Why do some references classify `SELECT` as DML while others call it DQL?

## 6.2 DDL exercises

1. Create a schema named `practice`.
2. Create a table named `courses` with `course_id`, `course_name`, and `duration_months`.
3. Add a `fee` column with an appropriate numeric type.
4. Rename `duration_months` to `duration_in_months`.
5. Add a check constraint that prevents a non-positive duration.
6. Remove the `fee` column.
7. Empty the table without removing its structure.
8. Drop the table.
9. Explain the difference between `DROP TABLE` and `TRUNCATE TABLE`.

## 6.3 DML exercises

Using the `employees` table:

1. Insert three employee records.
2. Insert a record while providing only the required columns.
3. Increase the salary of one employee.
4. Increase the salary of all employees in a selected department by 5%.
5. Change the city for employees whose city is `NULL`.
6. Delete one employee using their ID.
7. Return the rows affected by an update using `RETURNING`.
8. Explain why an `UPDATE` without `WHERE` can be dangerous.
9. Use `INSERT ... ON CONFLICT DO NOTHING` with a duplicate employee ID.
10. If using PostgreSQL 15 or later, practise a simple `MERGE`.

## 6.4 TCL exercises

1. Start a transaction and update an employee's salary.
2. Roll back the update and verify the original value.
3. Start another transaction and commit an update.
4. Create a savepoint after the first update.
5. Make a second update and roll back to the savepoint.
6. Explain the four ACID properties.
7. Explain what autocommit means in a database client.
8. Why is a bank transfer a good example of a transaction?

## 6.5 Mini practical challenge

Create a table named `product_inventory` with:

- `product_id` as the primary key.
- `product_name` as a required text column.
- `quantity` as an integer that cannot be negative.
- `unit_price` as a numeric value that cannot be negative.

Then:

1. Insert at least five products.
2. Increase the quantity of one product.
3. Update the price of products in a selected category (add a category column if needed).
4. Delete one product.
5. Use a transaction to make two related changes.
6. Roll back one test transaction and verify that its changes were undone.
7. Add a column using `ALTER TABLE`.
8. Write a query to display the remaining inventory.

---

# 7. Quick Revision Sheet

| Command | Purpose | Example |
|---|---|---|
| `CREATE` | Create a database object | `CREATE TABLE ...` |
| `ALTER` | Change an object definition | `ALTER TABLE ... ADD COLUMN ...` |
| `DROP` | Remove an object | `DROP TABLE ...` |
| `TRUNCATE` | Remove all rows from a table | `TRUNCATE TABLE ...` |
| `INSERT` | Add rows | `INSERT INTO ... VALUES ...` |
| `UPDATE` | Modify rows | `UPDATE ... SET ... WHERE ...` |
| `DELETE` | Remove selected rows | `DELETE FROM ... WHERE ...` |
| `MERGE` | Apply conditional source-to-target changes | `MERGE INTO ...` |
| `SELECT` | Retrieve data | `SELECT ... FROM ...` |
| `GRANT` | Give privileges | `GRANT SELECT ON ... TO ...` |
| `REVOKE` | Remove privileges | `REVOKE SELECT ON ... FROM ...` |
| `BEGIN` | Start a transaction | `BEGIN;` |
| `COMMIT` | Save transaction changes | `COMMIT;` |
| `ROLLBACK` | Undo uncommitted transaction changes | `ROLLBACK;` |
| `SAVEPOINT` | Mark a point within a transaction | `SAVEPOINT point_name;` |
| `ROLLBACK TO SAVEPOINT` | Undo changes after a savepoint | `ROLLBACK TO SAVEPOINT point_name;` |
| `RELEASE SAVEPOINT` | Remove a savepoint | `RELEASE SAVEPOINT point_name;` |

## The most important distinctions

- **DDL:** Defines database structures.
- **DML:** Changes records stored in tables.
- **DQL:** Retrieves data.
- **DCL:** Controls access and permissions.
- **TCL:** Controls transactions.
- **DELETE:** Removes rows, optionally selected with `WHERE`.
- **TRUNCATE:** Removes all rows but keeps the table.
- **DROP:** Removes the database object itself.
- **COMMIT:** Keeps the current transaction's changes.
- **ROLLBACK:** Discards uncommitted changes.
- **SAVEPOINT:** Allows a partial rollback inside a transaction.

---

## Completion Checklist

Use this checklist after studying and practising the folder:

- [ ] I can explain the five common SQL command categories.
- [ ] I understand why `SELECT` is sometimes classified separately as DQL.
- [ ] I can create schemas and tables using DDL.
- [ ] I can modify tables using `ALTER TABLE`.
- [ ] I understand the difference between `DROP`, `TRUNCATE`, and `DELETE`.
- [ ] I can insert one row and multiple rows.
- [ ] I can update and delete selected records safely.
- [ ] I understand `RETURNING` and basic `ON CONFLICT` usage.
- [ ] I understand the purpose of `MERGE`.
- [ ] I can start, commit, and roll back a transaction.
- [ ] I can use savepoints for partial rollback.
- [ ] I can explain ACID properties.
- [ ] I understand how autocommit affects query execution.

**End of `02-SQL-Commands` notes.**
