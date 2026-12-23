# Database Fundamentals — Complete Notes

These notes cover the concepts mapped to all nine subfolders in `01-Database-Fundamentals/`. The examples use **PostgreSQL** unless stated otherwise.

> **Learning purpose:** This document is an AI-generated study reference prepared to explain the concepts and support learning and revision. Use it alongside the course, your own SQL practice files, and official documentation.

---

## Contents

1. [Database Concepts](#1-database-concepts)
2. [PostgreSQL Setup](#2-postgresql-setup)
3. [Databases and Schemas](#3-databases-and-schemas)
4. [Database Objects](#4-database-objects)
5. [Tables, Rows, and Columns](#5-tables-rows-and-columns)
6. [PostgreSQL Data Types](#6-postgresql-data-types)
7. [Constraints and Data Integrity](#7-constraints-and-data-integrity)
8. [Data Modeling](#8-data-modeling)
9. [Table Creation](#9-table-creation)
10. [A Complete Mini Example](#10-a-complete-mini-example)
11. [Important Terms to Remember](#11-important-terms-to-remember)
12. [Practice Questions](#12-practice-questions)

---

# 1. Database Concepts

## 1.1 What is data?

**Data** is a collection of raw facts or values. Examples include a student's name, an order date, a product price, or an employee's ID. Data becomes more useful when it is organised, processed, and interpreted in context.

## 1.2 What is a database?

A **database** is an organised collection of related data that can be stored, accessed, managed, and updated. A college database, for example, might contain information about students, courses, faculty members, enrolments, and examination results.

A database is more than a collection of files: it has a defined structure and rules that help keep information organised and reliable.

### Why use a database?

- **Organisation:** Store related information in a structured way.
- **Retrieval:** Find required information using queries.
- **Consistency:** Apply rules so that invalid or contradictory data is less likely to enter the system.
- **Reduced duplication:** Store a fact in an appropriate place and refer to it when needed.
- **Security:** Control who can access or modify data.
- **Concurrent access:** Allow multiple users or applications to work with data safely.
- **Backup and recovery:** Support recovery after failures or accidental changes.

## 1.3 What is a DBMS?

A **Database Management System (DBMS)** is software that allows users and applications to define, create, store, retrieve, update, and administer databases.

The database is the organised data; the DBMS is the software that manages it.

Examples of DBMS products include:

- PostgreSQL
- MySQL
- SQLite
- Oracle Database
- Microsoft SQL Server

## 1.4 Database vs. DBMS

| Database | DBMS |
|---|---|
| An organised collection of data. | Software that manages databases. |
| Contains the stored information. | Provides tools and rules to create, query, secure, and maintain that information. |
| Example: a college database containing students and courses. | Example: PostgreSQL managing that college database. |

## 1.5 Common database types

Database systems can be grouped in different ways. These categories describe data organisation and access patterns; they are not all mutually exclusive.

### Relational databases

A **relational database** stores data in tables made up of rows and columns. Tables can be related through keys.

Example: `Students`, `Courses`, and `Enrollments` tables can be linked using student and course identifiers.

Relational databases commonly use SQL and are suitable when data has a clear structure and relationships that need reliable constraints and transactions.

Examples: PostgreSQL, MySQL, SQLite, Oracle Database, and SQL Server.

### Non-relational databases

A **non-relational database** does not rely exclusively on the traditional relational-table model. Different systems use different data models, such as documents, key-value pairs, wide columns, or graphs.

Examples include MongoDB (document), Redis (key-value), Cassandra (wide-column), and Neo4j (graph).

Non-relational does not mean “no structure”; each system has its own way of organising and validating data.

### Other useful classifications

- **Centralised database:** Data is managed at a central system or location.
- **Distributed database:** Data is stored across multiple networked machines or locations and managed as a coordinated system.
- **Cloud-hosted database:** The database runs on infrastructure provided or managed through a cloud platform. It may still be relational or non-relational.
- **Embedded database:** The database engine runs within or alongside an application. SQLite is a common example.

## 1.6 What is SQL?

**SQL (Structured Query Language)** is the standard language used to define, query, and manipulate data in relational database systems. PostgreSQL supports SQL and adds its own extensions and features.

Common SQL tasks include:

- Defining database structures, such as tables.
- Inserting, retrieving, updating, and deleting records.
- Defining constraints and relationships.
- Managing transactions and permissions.
- Creating views, functions, and other database objects.

SQL is declarative: you generally describe *what result you want*, while the database system determines how to execute the query.

## 1.7 What is PostgreSQL?

**PostgreSQL** is a powerful, open-source object-relational database management system (often shortened to ORDBMS or described simply as a relational DBMS). It supports SQL, transactions, constraints, indexes, views, functions, extensions, and many advanced data types and features.

For this repository, PostgreSQL is the database system used for practice. SQL examples should therefore use PostgreSQL-compatible syntax.

### SQL vs. PostgreSQL

| SQL | PostgreSQL |
|---|---|
| A database query language. | A database management system. |
| Defines the language used to communicate with relational databases. | Implements SQL and provides database storage, execution, administration, and additional features. |
| SQL syntax has standard elements and implementation differences. | PostgreSQL supports standard SQL features plus PostgreSQL-specific syntax and capabilities. |

**Remember:** SQL is the language; PostgreSQL is one system that understands and executes it.

---

# 2. PostgreSQL Setup

## 2.1 The components in a local PostgreSQL setup

A typical local learning setup has three distinct parts:

1. **PostgreSQL Server:** The database engine. It manages databases, stores data, executes SQL, and handles connections.
2. **Database client:** A program used to connect to the server, send SQL statements, and inspect results. This repository's primary course uses DBeaver.
3. **Code editor and repository:** VS Code can be used to write and organise `.sql` files, Markdown notes, and Git-tracked learning material.

These tools have different responsibilities. DBeaver and VS Code do not replace the PostgreSQL server.

## 2.2 What is the PostgreSQL server?

The PostgreSQL server is the running database service (commonly called a **database server** or **server process**). It accepts client connections, checks permissions, executes statements, and reads or writes database data.

Even when the server and client are installed on the same laptop, they communicate through a connection. A client sends a query to PostgreSQL; PostgreSQL executes it and returns a result or an error.

## 2.3 What is DBeaver?

**DBeaver** is a database client with a graphical interface. It supports many database systems, including PostgreSQL.

With DBeaver, you can:

- Create and save a connection to a PostgreSQL server.
- Browse databases, schemas, tables, and other objects.
- Open an SQL editor and execute queries.
- Inspect query results in a grid.
- View table structure and data.

DBeaver is a client, not the database engine. If you remove DBeaver but keep PostgreSQL running, your databases remain managed by PostgreSQL and can be accessed through another compatible client.

## 2.4 What is pgAdmin?

**pgAdmin** is a graphical administration and development tool designed specifically for PostgreSQL. It can connect to PostgreSQL servers, browse database objects, run SQL, and manage many server settings and objects.

DBeaver and pgAdmin overlap in common tasks such as connecting to a server, running queries, and browsing tables. You do not need both just to learn SQL. Data with Jay's course uses DBeaver, so following that interface makes it easier to match the demonstrations.

## 2.5 What is VS Code's role?

**Visual Studio Code (VS Code)** is a general-purpose code editor. It is useful for maintaining the repository:

- `.sql` files contain runnable SQL scripts.
- `.md` files contain explanations and study notes.
- Git integration helps track changes and publish files to GitHub.

A PostgreSQL extension can provide a way to connect to a PostgreSQL server and execute queries from VS Code. Extension features and workflows can vary by extension and version. Alternatively, write and save the SQL file in VS Code, then open or run the same file in DBeaver.

The key distinction is:

- VS Code stores and edits your source files.
- PostgreSQL stores and manages the actual database and its records.
- DBeaver (or another client) sends commands to PostgreSQL and displays the results.

## 2.6 Typical local connection details

A common local PostgreSQL connection uses these values, unless they were changed during installation or configuration:

| Setting | Common local value | Meaning |
|---|---|---|
| Host | `localhost` | The same computer on which the client is running. |
| Port | `5432` | PostgreSQL's default TCP port. |
| Username | `postgres` | The default administrative role commonly created during installation. |
| Password | The password chosen during setup | Authenticates the role. |
| Database | `postgres` | A default database commonly available for an initial connection. |

Do not assume these values if the installation was customised. Use the actual host, port, username, password, and database configured on your machine. Never commit passwords or connection secrets to GitHub.

## 2.7 What happens when a query runs?

1. You write a SQL statement in a client or editor.
2. The client sends the statement through its connection to PostgreSQL.
3. PostgreSQL checks syntax, permissions, object names, and constraints as relevant.
4. PostgreSQL executes the statement.
5. The client displays the returned rows, a completion message, or an error.

For example, `SELECT * FROM students;` asks PostgreSQL to return rows from the `students` table. The table is stored in the PostgreSQL database, not inside the VS Code file.

## 2.8 A sensible workflow for this repository

1. Keep the learning repository open in VS Code.
2. Write and save each topic's `.sql` script in its mapped folder.
3. Connect DBeaver to your local PostgreSQL server.
4. Open the saved `.sql` file in DBeaver or otherwise execute that saved file against the intended database.
5. Inspect the result in DBeaver.
6. Return to VS Code to refine and save the script.
7. Commit and push the `.sql` and `.md` files to GitHub.

Avoid maintaining separate, diverging copies of the same script. The repository copy should be the version you intend to keep.

---

# 3. Databases and Schemas

## 3.1 What is a database?

In PostgreSQL, a **database** is a named collection of database objects. It provides a separate database-level environment within a PostgreSQL server. A PostgreSQL server can manage multiple databases.

Examples might include:

- `college_db` for student and course information.
- `inventory_db` for products and stock.
- `sales_db` for orders and transactions.

A connection is made to a particular database. Objects such as ordinary tables and views belong to schemas within that database.

## 3.2 Creating a database

```sql
CREATE DATABASE college_db;
```

This asks PostgreSQL to create a database named `college_db`.

Important PostgreSQL note: `CREATE DATABASE` cannot run inside a transaction block. In many graphical clients, execute this statement separately, then connect to the newly created database before creating its schemas and tables.

## 3.3 Connecting to a database

The method for changing the active database depends on the client. In DBeaver, edit or create a connection whose database field is `college_db`, or use the database navigator to connect to it. In the `psql` command-line client, the `\c college_db` or `\connect college_db` meta-command changes the connection's database.

`\c` is a `psql` client command, not an SQL statement; it will not run as ordinary SQL in every editor.

## 3.4 What is a schema?

A **schema** is a named namespace inside a PostgreSQL database. It groups objects such as tables, views, functions, and types. Schemas help organise objects and can help control access.

A useful analogy:

- PostgreSQL server = the overall managed database service.
- Database = a particular database environment on that server.
- Schema = a namespace or organisational area inside that database.
- Table = a structured object inside a schema.

A database can contain multiple schemas. For example, `college_db` could contain `academic`, `administration`, and `finance` schemas.

## 3.5 Creating and using a schema

```sql
CREATE SCHEMA academic;

CREATE TABLE academic.students (
    student_id INTEGER,
    student_name VARCHAR(100)
);
```

The qualified name `academic.students` identifies the `students` table in the `academic` schema.

To create a schema owned by a particular role, PostgreSQL also supports:

```sql
CREATE SCHEMA academic AUTHORIZATION some_role;
```

The role must exist and the executing user must have the necessary privileges.

## 3.6 The `public` schema and search path

New PostgreSQL databases commonly include a schema named `public`. When an object name is written without a schema, PostgreSQL uses the connection's `search_path` to determine which schemas to search.

For example:

```sql
SELECT * FROM students;
```

may resolve to a table in a schema on the current search path. To remove ambiguity, qualify the name:

```sql
SELECT * FROM academic.students;
```

For learning and project scripts, explicitly qualifying important objects can make it clearer where they belong.

## 3.7 Database vs. schema

| Database | Schema |
|---|---|
| A separate database environment within a PostgreSQL server. | A namespace inside a database. |
| A client connection connects to one database at a time. | A database can contain multiple schemas. |
| Created with `CREATE DATABASE`. | Created with `CREATE SCHEMA`. |
| Objects are organised within schemas in that database. | Contains objects such as tables, views, and functions. |

## 3.8 Useful commands

```sql
-- Create a database (run outside a transaction block)
CREATE DATABASE college_db;

-- After connecting to college_db:
CREATE SCHEMA academic;

-- Create a table inside the schema
CREATE TABLE academic.students (
    student_id INTEGER,
    student_name VARCHAR(100)
);

-- Remove an empty schema
DROP SCHEMA academic;

-- Remove a schema and its contained objects (use carefully)
DROP SCHEMA academic CASCADE;
```

`CASCADE` can remove dependent objects. Use it cautiously, especially outside disposable practice databases.

---

# 4. Database Objects

A **database object** is a named structure or programmable component managed by the DBMS. PostgreSQL provides several kinds of objects. The most important ones for this learning path are listed below.

## 4.1 Tables

A **table** stores data in rows and columns. For example, a `students` table may have columns for a student ID, name, and date of birth. Tables are covered in more detail in the next section.

## 4.2 Views

A **view** is a named query that can be queried like a table. A regular view generally stores the query definition, not a separate copy of the query result.

```sql
CREATE VIEW academic.current_students AS
SELECT student_id, student_name
FROM academic.students;
```

You can query it with:

```sql
SELECT *
FROM academic.current_students;
```

A view can simplify repeated queries and provide a controlled presentation of underlying data. The data returned by a normal view reflects the underlying tables when the view is queried.

## 4.3 Materialized views

A **materialized view** stores the result of its defining query. This can make repeated reads faster for expensive queries, but the stored result can become out of date until refreshed.

```sql
CREATE MATERIALIZED VIEW academic.student_summary AS
SELECT COUNT(*) AS total_students
FROM academic.students;

REFRESH MATERIALIZED VIEW academic.student_summary;
```

Unlike a normal view, a materialized view needs an explicit refresh to update its stored result.

## 4.4 Indexes

An **index** is a data structure that PostgreSQL can use to find rows more efficiently for suitable queries. Indexes can improve read performance, but they require storage and add work to data modifications.

```sql
CREATE INDEX idx_students_name
ON academic.students (student_name);
```

An index does not guarantee that every query will use it. PostgreSQL's query planner chooses a plan based on the query, statistics, and estimated costs.

## 4.5 Sequences and identity columns

A **sequence** generates a series of numeric values, often for identifiers. PostgreSQL identity columns provide a convenient standards-based way to associate a sequence with a table column.

```sql
CREATE TABLE academic.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);
```

The database generates the identifier when a row is inserted without an explicit value for that column.

## 4.6 Functions

A **function** is a named routine that can accept inputs and return a value or a set of values. PostgreSQL functions can be written in SQL or supported procedural languages such as PL/pgSQL.

Functions are covered in depth in the later `08-Database-Objects-And-Programming/` folder. At this stage, recognise that functions are database objects.

## 4.7 Procedures

A **procedure** is a stored routine invoked with `CALL`. PostgreSQL procedures can perform operations and can support transaction control in permitted contexts. They differ from functions in how they are invoked and in their return-value model.

## 4.8 Triggers

A **trigger** is a database mechanism that automatically invokes a trigger function when a specified event occurs on a table or view, such as an `INSERT`, `UPDATE`, or `DELETE`. Triggers are covered later in the repository's supplementary topic folder.

## 4.9 Constraints

A **constraint** is a rule attached to a table or column that restricts which data can be stored. Examples include `NOT NULL`, `UNIQUE`, `PRIMARY KEY`, `FOREIGN KEY`, and `CHECK`. Constraints are covered in Section 7 of these notes.

## 4.10 Roles and privileges

A **role** is a PostgreSQL identity that can own objects and receive privileges. Roles are used to manage authentication and authorisation. A user is a role with the ability to log in.

Privileges determine what a role can do, such as connect to a database, use a schema, or select from a table. Database security is a broader topic, but remember that object ownership and permissions matter when working with shared databases.

## 4.11 Object summary

| Object | Main purpose |
|---|---|
| Table | Stores rows of data. |
| View | Presents the result of a saved query. |
| Materialized view | Stores a query result that can be refreshed. |
| Index | Helps PostgreSQL locate rows efficiently for suitable queries. |
| Sequence | Generates sequential values. |
| Function | Performs a reusable routine and returns a value or set. |
| Procedure | Runs a stored routine invoked with `CALL`. |
| Trigger | Automatically invokes a trigger function in response to a defined event. |
| Constraint | Enforces a rule on stored data. |
| Role | Represents an identity used for ownership and permissions. |

---

# 5. Tables, Rows, and Columns

## 5.1 What is a table?

A **table** is a database object that organises related data into rows and columns. Each table should represent one type of entity or relationship, such as students, products, orders, or course enrolments.

Example: a `students` table.

| student_id | first_name | age | course |
|---:|---|---:|---|
| 1 | Asha | 19 | CSE |
| 2 | Ravi | 20 | IT |
| 3 | Meera | 18 | CSE |

## 5.2 What is a row?

A **row** (also called a record or tuple) represents one occurrence of the entity described by the table.

In the example, the row containing `1, Asha, 19, CSE` represents one student record.

## 5.3 What is a column?

A **column** (also called an attribute or field) represents one property recorded for every row in the table.

In the example:

- `student_id` identifies a student.
- `first_name` stores the student's first name.
- `age` stores the student's age.
- `course` stores the course value used in this simple example.

Every column has a name and a data type. It may also have constraints such as `NOT NULL` or `UNIQUE`.

## 5.4 What is a cell?

A **cell** is the value at the intersection of one row and one column. For example, the value `Asha` is the cell value for `first_name` in the first row.

## 5.5 Important table terminology

| Term | Meaning |
|---|---|
| Table | Collection of related rows and columns. |
| Row / record / tuple | One stored record. |
| Column / field / attribute | One property of the records. |
| Cell | One value at a row-column intersection. |
| Schema | Namespace containing the table. |
| Primary key | Column or combination of columns that uniquely identifies a row. |
| Foreign key | Column or combination of columns that references a key in another table or the same table. |

## 5.6 Why should each table have a clear purpose?

A well-designed table represents one subject or relationship. Mixing unrelated facts into one large table can cause repeated data and update problems.

For example, storing a customer's address on every order repeats the address. If the customer changes address, many rows may need updating. A separate `customers` table and an `orders` table linked by `customer_id` can reduce this repetition, depending on the business rules and whether historical address snapshots are required.

## 5.7 SQL example

```sql
CREATE TABLE students (
    student_id INTEGER,
    first_name VARCHAR(50),
    age SMALLINT,
    course VARCHAR(50)
);

INSERT INTO students (student_id, first_name, age, course)
VALUES
    (1, 'Asha', 19, 'CSE'),
    (2, 'Ravi', 20, 'IT');

SELECT * FROM students;
```

The `CREATE TABLE` statement defines the table structure. `INSERT` adds rows. `SELECT` retrieves rows. The detailed table-definition rules are covered in Section 9.

---

# 6. PostgreSQL Data Types

## 6.1 What is a data type?

A **data type** defines what kind of value a column or expression can hold and what operations are appropriate for that value. Choosing suitable data types improves correctness, clarity, and storage efficiency.

For example, a person's age should normally be stored as an integer, while a date of birth should use a date type rather than arbitrary text.

## 6.2 Numeric types

| Type | Description | Example use |
|---|---|---|
| `SMALLINT` | Small-range whole number. | Small counts or ages when the range is known. |
| `INTEGER` / `INT` | Common whole-number type. | IDs, quantities, counts. |
| `BIGINT` | Large-range whole number. | Very large identifiers or counts. |
| `NUMERIC(p, s)` / `DECIMAL(p, s)` | Exact decimal number with specified precision and scale. | Money amounts, exact decimal measurements. |
| `REAL` | Approximate single-precision floating-point number. | Scientific or approximate calculations. |
| `DOUBLE PRECISION` | Approximate double-precision floating-point number. | Scientific or approximate calculations needing more precision than `REAL`. |

`NUMERIC(8,2)` allows up to eight total digits, with two digits after the decimal point. It is usually preferable to floating-point types for exact decimal values such as currency amounts.

```sql
price NUMERIC(10, 2)
quantity INTEGER
```

Floating-point types are approximate. They can produce small representation differences, so they are not normally the right choice for exact financial amounts.

## 6.3 Character and text types

| Type | Description | Example use |
|---|---|---|
| `CHAR(n)` | Fixed-length character type; values are space-padded to the declared length. | Fixed-width codes when appropriate. |
| `VARCHAR(n)` | Variable-length character type with a maximum length. | Names or labels with a defined maximum. |
| `TEXT` | Variable-length text without a declared length limit. | Descriptions, comments, and general text. |

In PostgreSQL, `VARCHAR(n)` and `TEXT` have similar performance characteristics in ordinary use. Choose based on whether a maximum length is a meaningful data rule, not because one is automatically faster.

```sql
first_name VARCHAR(60)
description TEXT
country_code CHAR(2)
```

## 6.4 Date and time types

| Type | Stores | Example |
|---|---|---|
| `DATE` | Calendar date. | `2026-12-23` |
| `TIME` | Time of day, without a date. | `14:30:00` |
| `TIMESTAMP` | Date and time without time-zone handling. | `2026-12-23 14:30:00` |
| `TIMESTAMPTZ` | Timestamp with time-zone-aware semantics. | A moment in time represented with time-zone conversion. |
| `INTERVAL` | A duration or span of time. | `3 days`, `2 hours` |

PostgreSQL's `TIMESTAMP WITH TIME ZONE` is commonly abbreviated `TIMESTAMPTZ`. It stores an absolute instant and displays it according to the session time zone; it does not preserve the original named time zone entered by the user.

Use `DATE` for a date of birth, `TIMESTAMPTZ` for an event time that represents a real-world instant across time zones, and `INTERVAL` for durations.

## 6.5 Boolean type

`BOOLEAN` stores one of three states:

- `TRUE`
- `FALSE`
- `NULL` (unknown or missing)

```sql
is_active BOOLEAN DEFAULT TRUE
```

A Boolean column can be useful for flags such as whether an account is active. Remember that `NULL` is not the same as `FALSE`.

## 6.6 UUID type

`UUID` stores a universally unique identifier, commonly used as an identifier across systems.

```sql
user_id UUID
```

A UUID is not the same as an integer sequence. It can be useful when identifiers need to be generated across different systems without coordinating a single numeric sequence.

## 6.7 Other useful PostgreSQL types

- `JSON` and `JSONB`: Store JSON data. `JSONB` stores a decomposed binary representation and supports efficient processing and indexing for many use cases.
- `BYTEA`: Stores binary data.
- Array types: Store arrays of values of a specified element type, such as `INTEGER[]`.
- Geometric and network address types: PostgreSQL provides specialised types for certain data domains.

These are useful to recognise, even if they are not the main focus of this introductory folder.

## 6.8 Choosing a suitable data type

Ask these questions when designing a column:

1. What kind of real-world value does this column represent?
2. Is it a whole number, exact decimal, approximate number, text, date/time, or Boolean?
3. What range or maximum length is valid?
4. Does the value need exact decimal representation?
5. Does the value represent a point in time across time zones?
6. Is there a specialised PostgreSQL type that better represents it?

Examples:

```sql
CREATE TABLE products (
    product_id BIGINT,
    product_name VARCHAR(150),
    description TEXT,
    price NUMERIC(10, 2),
    quantity_in_stock INTEGER,
    is_available BOOLEAN,
    created_at TIMESTAMPTZ
);
```

## 6.9 Type conversion and casting

A value sometimes needs to be converted from one type to another. PostgreSQL supports the `CAST()` syntax and the `::` cast operator.

```sql
SELECT CAST('42' AS INTEGER);

SELECT '2026-12-23'::DATE;

SELECT 19::TEXT;
```

A conversion can fail if the input text is not valid for the target type. Prefer storing data using the correct type in the first place rather than repeatedly converting it during queries.

---

# 7. Constraints and Data Integrity

## 7.1 What is data integrity?

**Data integrity** means that data remains accurate, valid, and consistent according to the rules of the application or business. A database helps enforce integrity through data types, constraints, keys, transactions, and other mechanisms.

For example:

- A student must have a valid identifier.
- An order must refer to an existing customer.
- A product price must not be negative if the business rules prohibit negative prices.
- A required name must not be missing.

## 7.2 What is a constraint?

A **constraint** is a rule defined on a table or column. PostgreSQL checks the rule when data is inserted or updated. If a statement would violate a constraint, PostgreSQL rejects that change.

Constraints protect the database even when data is entered by different applications or users.

## 7.3 NOT NULL

`NOT NULL` requires a column to contain a non-NULL value.

```sql
CREATE TABLE students (
    student_id INTEGER,
    student_name VARCHAR(100) NOT NULL
);
```

An insert that omits `student_name` or explicitly supplies `NULL` will fail unless a valid default supplies a value.

`NULL` means a value is missing or unknown; it is not the same as an empty string, zero, or `FALSE`.

## 7.4 UNIQUE

`UNIQUE` prevents duplicate values in a column or combination of columns, subject to PostgreSQL's NULL behaviour and any options specified.

```sql
CREATE TABLE users (
    user_id INTEGER,
    email VARCHAR(255) UNIQUE
);
```

A unique constraint is appropriate when the business rule says that a value must not be duplicated, such as an email address that identifies one account. If the rule involves multiple columns, define a table-level unique constraint:

```sql
CREATE TABLE course_enrolments (
    student_id INTEGER,
    course_id INTEGER,
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id)
);
```

By default, PostgreSQL allows multiple NULL values in a unique constraint because NULL values are not considered equal for this purpose. PostgreSQL also supports `UNIQUE NULLS NOT DISTINCT` when NULLs should be treated as equal for uniqueness.

## 7.5 PRIMARY KEY

A **primary key** uniquely identifies each row in a table. A primary key must be unique and not NULL. A table can have only one primary key constraint, but that key can consist of multiple columns (a composite primary key).

```sql
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);
```

A composite primary key example:

```sql
CREATE TABLE enrolments (
    student_id INTEGER,
    course_id INTEGER,
    enrolled_on DATE NOT NULL,
    PRIMARY KEY (student_id, course_id)
);
```

Choose a primary key that reliably identifies a row. It is often a generated identifier, but a natural key can also be appropriate when it is stable and genuinely unique.

## 7.6 FOREIGN KEY

A **foreign key** enforces a relationship by requiring a value in one table to match a referenced key in another table (or a suitable key in the same table). It prevents references to rows that do not exist.

```sql
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
);
```

An order cannot refer to a `customer_id` that is absent from `customers`.

### Referential actions

When a referenced row is updated or deleted, PostgreSQL can apply a referential action. Common options include:

- `NO ACTION`: Reject the operation if it would leave a foreign-key violation (the default behaviour).
- `RESTRICT`: Prevent the referenced row from being deleted or updated while dependent rows exist.
- `CASCADE`: Propagate the delete or update to referencing rows.
- `SET NULL`: Set the referencing foreign-key column(s) to NULL, if permitted.
- `SET DEFAULT`: Set the referencing column(s) to their default values, if those values satisfy the foreign key.

Example:

```sql
FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id)
    ON DELETE RESTRICT
```

Choose actions according to the real data-retention rules. `CASCADE` is powerful and should not be used automatically without understanding its effect.

## 7.7 CHECK

`CHECK` enforces a Boolean condition for each row. The condition must not evaluate to FALSE for the row to pass; a NULL/unknown result does not by itself violate a check constraint, so use `NOT NULL` as well when a value is required.

```sql
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0)
);
```

This prevents negative prices and stock quantities, while `NOT NULL` ensures the values are present.

## 7.8 DEFAULT

A `DEFAULT` clause supplies a value when an insert does not specify that column. It does not stop a user from explicitly inserting NULL unless the column also has `NOT NULL`.

```sql
CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

## 7.9 Identity columns

An identity column asks PostgreSQL to generate a value from an associated sequence when a value is not supplied.

```sql
CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL
);
```

`GENERATED ALWAYS` is stricter about accepting manually supplied values. `GENERATED BY DEFAULT` allows an explicitly supplied value to take precedence. Identity generation does not itself guarantee uniqueness; use a `PRIMARY KEY` or `UNIQUE` constraint when uniqueness is required.

## 7.10 Constraint levels

- **Column-level constraint:** Written alongside a column definition, such as `email TEXT UNIQUE`.
- **Table-level constraint:** Written separately and can refer to multiple columns, such as `PRIMARY KEY (student_id, course_id)`.

Both forms can enforce rules. Use named constraints when meaningful names make later maintenance easier.

```sql
CREATE TABLE employees (
    employee_id INTEGER,
    email VARCHAR(255),
    salary NUMERIC(12, 2),
    CONSTRAINT pk_employees PRIMARY KEY (employee_id),
    CONSTRAINT uq_employees_email UNIQUE (email),
    CONSTRAINT chk_employees_salary CHECK (salary >= 0)
);
```

## 7.11 Summary of common constraints

| Constraint | Rule enforced | Typical use |
|---|---|---|
| `NOT NULL` | A value must be present. | Required names or dates. |
| `UNIQUE` | Values (or combinations) must be unique. | Email address or code. |
| `PRIMARY KEY` | Unique, non-NULL row identifier. | Student ID or order ID. |
| `FOREIGN KEY` | Referenced value must exist. | Order's customer ID. |
| `CHECK` | A condition must be satisfied. | Price or quantity cannot be negative. |
| `DEFAULT` | Supplies a value when omitted. | Creation timestamp or initial status. |

`DEFAULT` is a column definition feature rather than a constraint in the same sense as the others, but it is commonly taught alongside them because it helps define valid row defaults.

---

# 8. Data Modeling

## 8.1 What is data modeling?

**Data modeling** is the process of planning how information will be represented, organised, and related in a database before or while implementing it. A good model reflects the real requirements and helps avoid unnecessary duplication, inconsistent data, and difficult queries.

Data modeling usually involves identifying:

- The entities or things the system needs to store.
- The attributes that describe each entity.
- The relationships between entities.
- The rules that make records valid.
- The identifiers used to distinguish records.

## 8.2 What is an entity?

An **entity** is a person, object, event, place, or concept about which the system stores information.

Examples in a college system:

- Student
- Course
- Instructor
- Enrolment

In a relational design, an entity commonly becomes a table.

## 8.3 What is an attribute?

An **attribute** is a property of an entity. For a `Student` entity, attributes might include `student_id`, `first_name`, `date_of_birth`, and `email`.

In a relational table, attributes commonly become columns.

## 8.4 What is a relationship?

A **relationship** describes how entities are associated.

For example:

- A student can enrol in multiple courses.
- A course can have multiple students.
- An instructor may teach multiple courses.

Relationships are implemented using keys, often foreign keys and junction tables.

## 8.5 Primary keys and foreign keys in a model

- A **primary key (PK)** uniquely identifies each row in its own table.
- A **foreign key (FK)** references a key in another table (or in the same table) and enforces referential integrity.

Example:

```text
Students
--------
student_id (PK)
student_name

Courses
-------
course_id (PK)
course_name

Enrollments
-----------
student_id (PK, FK -> Students.student_id)
course_id  (PK, FK -> Courses.course_id)
enrolled_on
```

The `Enrollments` table connects students and courses. The pair `(student_id, course_id)` can be a composite primary key if a student can enrol in a particular course only once in the modeled period. If repeat enrolments are allowed, the key design must reflect that requirement, perhaps by including a term or using a separate enrolment ID.

## 8.6 Relationship cardinality

Cardinality describes how many instances of one entity can be associated with instances of another.

### One-to-one (1:1)

One row in table A is associated with at most one row in table B, and vice versa.

Example: one employee has one assigned parking permit, if the business rules enforce one permit per employee and one employee per permit.

This can be implemented with a foreign key plus a `UNIQUE` constraint on the referencing column.

### One-to-many (1:N)

One row in table A can be associated with many rows in table B, while each row in B refers to one row in A.

Example: one customer can place many orders. The foreign key normally goes on the “many” side:

```text
Customers (1) ---- (many) Orders
```

`orders.customer_id` references `customers.customer_id`.

### Many-to-many (M:N)

Many rows in table A can be associated with many rows in table B.

Example: many students can take many courses. Relational databases usually implement this with a junction (bridge) table:

```text
Students (1) ---- (many) Enrollments (many) ---- (1) Courses
```

The junction table stores the foreign keys and any attributes of the relationship, such as enrolment date or grade.

## 8.7 What is an ER diagram?

An **Entity-Relationship Diagram (ERD)** is a visual representation of entities, their attributes, and their relationships. It helps designers and developers understand the structure before implementing tables.

An ERD commonly shows:

- Entity/table names.
- Attributes/columns.
- Primary and foreign keys.
- Relationship lines.
- Cardinality, such as one-to-one, one-to-many, or many-to-many.

Different ERD notations display cardinality differently, but the underlying ideas are the same.

## 8.8 Normalisation

**Normalisation** is the process of structuring relational tables to reduce avoidable duplication and prevent certain data anomalies. It usually involves splitting data into related tables and defining keys and relationships.

### Why normalise?

A poorly designed table can create three common anomalies:

- **Insertion anomaly:** You cannot add one fact without also supplying an unrelated fact.
- **Update anomaly:** The same fact appears in multiple rows, so changing it in only some rows creates inconsistency.
- **Deletion anomaly:** Deleting one record accidentally removes the only stored copy of another fact.

### First Normal Form (1NF)

A table is in **First Normal Form (1NF)** when each column contains values treated as atomic for the intended relational design, and rows can be distinguished. Do not store repeating groups or multiple independent values in one cell when they should be represented as separate rows or related records.

Poor design:

| student_id | student_name | courses |
|---:|---|---|
| 1 | Asha | SQL, Python, Java |

A more relational design stores one enrolment per row in an `enrollments` table.

### Second Normal Form (2NF)

A table is in **Second Normal Form (2NF)** when it is in 1NF and every non-key attribute depends on the whole of each candidate key, not just part of a composite candidate key.

This matters especially when a table has a composite key. For example, if `(student_id, course_id)` is the key, a `student_name` attribute depends only on `student_id`, not on the entire pair. It belongs in the `students` table instead.

### Third Normal Form (3NF)

A table is in **Third Normal Form (3NF)** when it is in 2NF and non-key attributes do not depend transitively on a candidate key through another non-key attribute.

For example, if `student_id` determines `department_id`, and `department_id` determines `department_name`, then storing `department_name` repeatedly in the student table creates a transitive dependency. A separate `departments` table can represent that fact.

Normalisation is applied according to functional dependencies and business rules. These simplified examples illustrate the principles; real designs require examining the actual dependencies.

## 8.9 A simple college data model

A basic model could contain:

- `students`: one row per student.
- `courses`: one row per course.
- `enrollments`: one row per student-course enrolment.
- `instructors`: one row per instructor.

The `enrollments` table links students and courses. If instructors teach courses, that relationship can be represented with a foreign key in `courses` for a simple one-instructor-per-course model, or a separate junction table if multiple instructors can teach a course and instructors can teach multiple courses.

The correct structure depends on the real requirements, not merely on which columns are convenient to write.

## 8.10 Steps for designing a relational database

1. **Understand requirements:** Identify what the system must record and what questions it must answer.
2. **Identify entities:** List the main things about which data must be stored.
3. **Identify attributes:** Determine the properties needed for each entity.
4. **Choose identifiers:** Select primary keys for each entity.
5. **Identify relationships:** Determine how entities connect and their cardinality.
6. **Resolve many-to-many relationships:** Introduce junction tables where required.
7. **Choose data types:** Match column types to the values being stored.
8. **Define constraints:** Add primary keys, foreign keys, uniqueness, required values, and checks.
9. **Review normalisation:** Look for repeated facts and insertion, update, or deletion anomalies.
10. **Validate against use cases:** Check that the model supports the required operations and reports.

---

# 9. Table Creation

## 9.1 What does CREATE TABLE do?

`CREATE TABLE` is a Data Definition Language (DDL) statement that creates a new table definition in the current database and schema. The definition specifies the table name, columns, data types, and optional constraints and defaults.

General syntax:

```sql
CREATE TABLE [schema_name.]table_name (
    column_name data_type [column_constraint ...],
    column_name data_type [column_constraint ...],
    [table_constraint ...]
);
```

Square brackets in syntax descriptions indicate optional parts; they are not typed literally.

## 9.2 Create a basic table

```sql
CREATE TABLE students (
    student_id INTEGER,
    student_name VARCHAR(100),
    age SMALLINT,
    course VARCHAR(50)
);
```

This creates a table with four columns. It does not automatically make `student_id` unique or require `student_name`; add constraints when the rules require them.

## 9.3 Create a table with constraints

```sql
CREATE TABLE students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE,
    age SMALLINT CHECK (age >= 0),
    course VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_students PRIMARY KEY (student_id)
);
```

This table:

- Generates `student_id` values automatically.
- Requires a student name and course.
- Prevents duplicate non-NULL email values under the unique rule.
- Rejects negative ages, while allowing NULL age values because no `NOT NULL` rule was specified for `age`.
- Supplies the current timestamp when `created_at` is omitted.
- Uses `student_id` as the primary key.

## 9.4 Column-level and table-level constraints

Column-level example:

```sql
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);
```

Table-level example:

```sql
CREATE TABLE course_enrolments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_course_enrolments PRIMARY KEY (student_id, course_id)
);
```

Use a table-level constraint when the rule involves multiple columns, such as a composite primary key or a multi-column unique rule.

## 9.5 Creating related tables in the correct order

When one table references another through a foreign key, create the referenced table first.

```sql
CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE
);

CREATE TABLE orders (
    order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0),
    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
);
```

The `customers` table must exist before the `orders` table can create its foreign-key reference to it.

## 9.6 IF NOT EXISTS

PostgreSQL supports `IF NOT EXISTS`:

```sql
CREATE TABLE IF NOT EXISTS students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);
```

This avoids an error if a relation with that name already exists in the target schema. It does **not** verify that the existing table has the same columns or constraints as the definition in the statement. Do not use it as a substitute for checking your schema.

## 9.7 Temporary tables (preview)

A temporary table is intended for temporary work and is generally visible only within the database session that created it. The detailed topic belongs in `07-Advanced-SQL/03-Temporary-Tables/`.

```sql
CREATE TEMP TABLE working_students (
    student_id INTEGER,
    student_name TEXT
);
```

Temporary-table lifetime and behaviour depend on session and `ON COMMIT` settings. Do not confuse a temporary table with a permanent project table.

## 9.8 Inspecting a table

You can inspect table definitions through DBeaver's database navigator and table properties. PostgreSQL also exposes metadata through system catalogs and information schema views.

For example, to list columns in a table:

```sql
SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'students'
ORDER BY ordinal_position;
```

Change `table_schema` if the table is in a different schema.

## 9.9 ALTER TABLE (preview)

`ALTER TABLE` changes an existing table definition. It is part of DDL and is studied with SQL command categories in the next main folder, but it is useful to recognise here.

```sql
ALTER TABLE students
ADD COLUMN phone_number VARCHAR(20);
```

Other common operations include renaming a column, changing a column type, adding or dropping a constraint, and changing a default. Always consider how a structural change affects existing rows and dependent objects.

## 9.10 DROP TABLE

`DROP TABLE` removes a table definition and its stored data.

```sql
DROP TABLE students;
```

`DROP TABLE IF EXISTS students;` avoids an error if the table does not exist. `CASCADE` can remove dependent objects and should be used with care.

Do not confuse:

- `DROP TABLE`: removes the table itself and its data.
- `DELETE FROM table_name`: removes selected rows (or all rows if no `WHERE` clause is used), leaving the table definition.
- `TRUNCATE TABLE`: removes all rows efficiently while leaving the table definition.

These operations are covered further in the SQL command section.

---

# 10. A Complete Mini Example

This example combines databases, schemas, tables, data types, keys, constraints, and relationships. Run the database creation statement separately, connect to the new database, and then run the remaining statements.

## Step 1: Create the database

```sql
CREATE DATABASE college_db;
```

Connect your client to `college_db` before continuing.

## Step 2: Create a schema

```sql
CREATE SCHEMA college;
```

## Step 3: Create the students table

```sql
CREATE TABLE college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    date_of_birth DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

## Step 4: Create the courses table

```sql
CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_name VARCHAR(120) NOT NULL UNIQUE,
    credits SMALLINT NOT NULL CHECK (credits > 0)
);
```

## Step 5: Create the enrolments table

```sql
CREATE TABLE college.enrolments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    grade NUMERIC(5, 2) CHECK (grade BETWEEN 0 AND 100),
    CONSTRAINT pk_enrolments PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enrolments_student
        FOREIGN KEY (student_id)
        REFERENCES college.students (student_id),
    CONSTRAINT fk_enrolments_course
        FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
);
```

## Step 6: Insert sample records

```sql
INSERT INTO college.students (full_name, email, date_of_birth)
VALUES
    ('Asha Mehta', 'asha@example.com', '2007-04-12'),
    ('Ravi Shah', 'ravi@example.com', '2006-11-03');

INSERT INTO college.courses (course_name, credits)
VALUES
    ('Database Systems', 4),
    ('Programming Fundamentals', 3);

INSERT INTO college.enrolments (student_id, course_id, grade)
VALUES
    (1, 1, 91.50),
    (1, 2, 87.00),
    (2, 1, 82.00);
```

The generated identity values in this clean example will ordinarily begin at 1, but in a database that already contains data, never assume a particular generated ID. Retrieve generated IDs or query the tables instead of hardcoding them.

## Step 7: Query the related data

```sql
SELECT
    s.full_name,
    c.course_name,
    e.enrolled_on,
    e.grade
FROM college.enrolments AS e
JOIN college.students AS s
    ON s.student_id = e.student_id
JOIN college.courses AS c
    ON c.course_id = e.course_id
ORDER BY s.full_name, c.course_name;
```

This query demonstrates why relationships and foreign keys matter: the enrolment table connects students with courses, and the query combines their information.

---

# 11. Important Terms to Remember

| Term | Short definition |
|---|---|
| Data | Raw facts or values. |
| Database | Organised collection of related data. |
| DBMS | Software used to manage databases. |
| Relational database | Database that organises data into related tables. |
| SQL | Language used to communicate with relational database systems. |
| PostgreSQL | Open-source relational/object-relational DBMS. |
| Database server | Running service/process that manages database operations. |
| Database client | Application that connects to a database server. |
| DBeaver | Multi-database graphical client. |
| pgAdmin | PostgreSQL-specific administration client. |
| VS Code | Code editor used to write and organise repository files. |
| Database | A named database environment within a PostgreSQL server. |
| Schema | Namespace inside a PostgreSQL database. |
| Table | Structure containing rows and columns. |
| Row | One record in a table. |
| Column | One attribute in a table. |
| Data type | Defines the kind of value a column can store. |
| Constraint | Rule that restricts valid data. |
| Primary key | Unique, non-NULL identifier for a row. |
| Foreign key | Reference to a key in another or the same table. |
| Entity | Thing or concept about which data is stored. |
| Attribute | Property of an entity. |
| Relationship | Association between entities. |
| Cardinality | Number of instances that can participate in a relationship. |
| ERD | Diagram showing entities, attributes, and relationships. |
| Normalisation | Structuring tables to reduce avoidable duplication and anomalies. |

---

# 12. Practice Questions

Try answering these without looking at the explanations first.

## Conceptual questions

1. What is the difference between data and a database?
2. What is a DBMS? Give four examples.
3. Explain the difference between SQL and PostgreSQL.
4. What is the difference between a relational and a non-relational database?
5. What is the role of the PostgreSQL server?
6. What is the difference between PostgreSQL, DBeaver, and VS Code?
7. What is the difference between a PostgreSQL database and a schema?
8. What are database objects? Name at least six.
9. Explain the difference between a table, row, column, and cell.
10. Why is choosing an appropriate data type important?
11. When would you use `NUMERIC` instead of `DOUBLE PRECISION`?
12. What is the difference between `DATE`, `TIMESTAMP`, and `TIMESTAMPTZ`?
13. What is a constraint, and why is it useful?
14. Differentiate `PRIMARY KEY` and `FOREIGN KEY`.
15. What is the difference between `UNIQUE` and `PRIMARY KEY`?
16. Explain one-to-one, one-to-many, and many-to-many relationships.
17. What is a junction table, and why is it used?
18. What is an ER diagram?
19. Explain insertion, update, and deletion anomalies.
20. What do 1NF, 2NF, and 3NF aim to achieve?

## Practical exercises

1. Create a database named `practice_db`.
2. Connect to it and create a schema named `training`.
3. Create a `departments` table with a primary key and a unique, non-NULL department name.
4. Create an `employees` table with an identity primary key, a required name, a non-negative salary, and a foreign key to `departments`.
5. Use suitable data types for an employee's joining date, salary, active status, and optional notes.
6. Insert at least three departments and five employees.
7. Try inserting an employee with a department ID that does not exist. Observe the foreign-key error.
8. Try inserting a negative salary. Observe the check-constraint error.
9. Query `information_schema.columns` to inspect the columns of your `employees` table.
10. Draw a small ERD for a library system with books, members, and loans. Identify the primary keys, foreign keys, and relationship cardinalities.

---

## Final learning checklist

- [ ] I can explain what a database and DBMS are.
- [ ] I can distinguish SQL from PostgreSQL.
- [ ] I understand the roles of PostgreSQL, DBeaver, and VS Code.
- [ ] I can explain databases, schemas, and qualified object names.
- [ ] I can identify common PostgreSQL database objects.
- [ ] I understand tables, rows, columns, and cells.
- [ ] I can select suitable PostgreSQL data types for common values.
- [ ] I understand `NOT NULL`, `UNIQUE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, and `DEFAULT`.
- [ ] I can identify entities, attributes, relationships, and cardinality.
- [ ] I understand the purpose of normalisation and the basic goals of 1NF, 2NF, and 3NF.
- [ ] I can create related PostgreSQL tables with suitable keys and constraints.
- [ ] I have completed the practical exercises in a PostgreSQL database.

**End of Folder 1 notes — `01-Database-Fundamentals/`.**
