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

| Object            | Main purpose                                                             |
| ----------------- | ------------------------------------------------------------------------ |
| Table             | Stores rows of data.                                                     |
| View              | Presents the result of a saved query.                                    |
| Materialized view | Stores a query result that can be refreshed.                             |
| Index             | Helps PostgreSQL locate rows efficiently for suitable queries.           |
| Sequence          | Generates sequential values.                                             |
| Function          | Performs a reusable routine and returns a value or set.                  |
| Procedure         | Runs a stored routine invoked with `CALL`.                               |
| Trigger           | Automatically invokes a trigger function in response to a defined event. |
| Constraint        | Enforces a rule on stored data.                                          |
| Role              | Represents an identity used for ownership and permissions.               |
