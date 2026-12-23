# Database Objects and Programming — Complete Notes

> **Purpose:** A structured study reference for the `08-Database-Objects-And-Programming` folder. It explains the concepts, PostgreSQL syntax, practical use cases, limitations, and common mistakes represented by the folder's seven topic directories. The examples use PostgreSQL. These notes are intended for learning and revision; run examples in a test database and adapt names and permissions to your environment.

## Contents

1. [Overview](#1-overview)
2. [Views](#2-views)
3. [Materialized Views](#3-materialized-views)
4. [Functions](#4-functions)
5. [Stored Procedures](#5-stored-procedures)
6. [Exception Handling](#6-exception-handling)
7. [Triggers](#7-triggers)
8. [Scheduled Tasks](#8-scheduled-tasks)
9. [Choosing the Right Database Object](#9-choosing-the-right-database-object)
10. [Security, Performance, and Maintainability](#10-security-performance-and-maintainability)
11. [Integrated Practice Example](#11-integrated-practice-example)
12. [Common Mistakes](#12-common-mistakes)
13. [Practice Exercises](#13-practice-exercises)
14. [Quick Revision Sheet](#14-quick-revision-sheet)
15. [Completion Checklist](#15-completion-checklist)

---

## 1. Overview

A relational database contains more than tables. PostgreSQL also supports reusable and programmable objects that organise access to data and move selected logic closer to the data.

| Object / feature | Main purpose | Stores data itself? |
|---|---|---|
| View | Reusable named query | No; it stores a query definition |
| Materialized view | Persist the result of a query | Yes, stores a result snapshot |
| Function | Reusable computation that returns a value or set | Not ordinarily; it can perform database operations subject to its definition |
| Procedure | Perform a database operation or sequence of operations | Not as an object; it can modify database data |
| Trigger | Automatically invoke a function when a table or other supported event occurs | No separate result storage; its function may change data |
| Scheduled task | Run a command at a planned time or interval | Depends on the command being run |

### 1.1 Why these objects matter

- **Reuse:** define a query or operation once rather than copy it into many applications.
- **Consistency:** centralise business rules so different callers use the same logic.
- **Abstraction:** expose a simpler interface without exposing every underlying table or expression.
- **Automation:** respond to data changes or run maintenance at planned intervals.
- **Performance:** precompute expensive summaries when the freshness trade-off is acceptable.
- **Governance:** control which users can read or execute particular objects.

### 1.2 PostgreSQL programming language

PostgreSQL supports SQL and procedural languages. The built-in procedural language most commonly used in introductory PostgreSQL programming is **PL/pgSQL**. It adds variables, control flow, loops, exception blocks, and procedural statements around SQL.

A SQL statement and a PostgreSQL client command are not the same thing. For example, `CREATE VIEW` is SQL. A command such as `\\dt` is a `psql` client meta-command, not SQL sent to the server. DBeaver and pgAdmin have their own interfaces and may not support every `psql` meta-command.

---

## 2. Views

Folder: `01-Views/Views.sql`

### 2.1 What is a view?

A **view** is a named query stored in the database. When a normal view is queried, PostgreSQL uses its stored query definition as part of the caller's query. A standard view does not store a separate, permanently refreshed copy of the query result.

Think of a view as a reusable window over one or more tables. It can hide complicated joins, select only approved columns, or present data in a convenient shape.

### 2.2 Creating a view

```sql
CREATE VIEW active_customers AS
SELECT customer_id, first_name, last_name, email
FROM customers
WHERE is_active = TRUE;
```

Query it like a table:

```sql
SELECT *
FROM active_customers;
```

The rows are based on the underlying table data at query time. If a customer becomes inactive, that customer no longer appears in the view the next time it is queried.

### 2.3 Naming and schema qualification

Views belong to schemas. Prefer schema-qualified names in production or multi-schema projects:

```sql
CREATE VIEW reporting.active_customers AS
SELECT customer_id, first_name, last_name
FROM app.customers
WHERE is_active;
```

A schema-qualified reference avoids ambiguity about which object's name is being used. Unqualified names are resolved through `search_path`.

### 2.4 Replacing and dropping a view

```sql
CREATE OR REPLACE VIEW reporting.active_customers AS
SELECT customer_id, first_name, last_name, email
FROM app.customers
WHERE is_active;
```

`CREATE OR REPLACE VIEW` is useful for changing a view definition while preserving its identity and dependent objects where PostgreSQL's replacement rules allow it. The existing output columns generally must remain compatible: existing columns cannot simply be renamed or have incompatible types through an ordinary replacement. For structural changes, plan dependencies and consider an explicit migration.

```sql
DROP VIEW reporting.active_customers;
```

Safer when absence is acceptable:

```sql
DROP VIEW IF EXISTS reporting.active_customers;
```

`CASCADE` can drop dependent objects too. Use it only when you have inspected the dependency impact. `RESTRICT` is the default behaviour: PostgreSQL refuses to drop the view if dependent objects require it.

### 2.5 Column aliases and calculated columns

```sql
CREATE VIEW reporting.order_summary AS
SELECT
    order_id,
    customer_id,
    order_date,
    subtotal,
    tax_amount,
    subtotal + tax_amount AS total_amount
FROM app.orders;
```

A view can expose expressions and aliases. Choose stable, meaningful column names because applications and other database objects may depend on them.

### 2.6 Views with joins and aggregation

```sql
CREATE VIEW reporting.customer_order_totals AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS lifetime_value
FROM app.customers AS c
LEFT JOIN app.orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;
```

This view presents a customer-level summary. The `LEFT JOIN` keeps customers who have no orders. `COUNT(o.order_id)` returns zero for such customers because the joined order identifier is NULL; `COUNT(*)` would count the preserved joined row and return one, which is a different result.

### 2.7 Can a view be updated?

Some simple views are automatically updatable. A view based on one base table, without features that make row mapping ambiguous, is often updatable. For example:

```sql
CREATE VIEW app.customer_contact AS
SELECT customer_id, email, phone
FROM app.customers;

UPDATE app.customer_contact
SET email = 'new@example.com'
WHERE customer_id = 10;
```

The update affects the underlying table when PostgreSQL can map the view row to a base-table row.

Views containing aggregates, `GROUP BY`, `DISTINCT`, set operations, or certain joins and expressions are generally not automatically updatable. PostgreSQL also supports `INSTEAD OF` triggers on views to define custom behaviour for attempted inserts, updates, or deletes.

**Important:** A view is not automatically a security boundary in every configuration. Review ownership, privileges, and view security options before exposing sensitive data.

### 2.8 Useful view options

- `WITH (security_barrier)` can be relevant when a view is used to enforce row filtering against potentially unsafe expressions. It is not a replacement for a complete security design.
- `WITH (security_invoker = true)` (supported in modern PostgreSQL releases) makes underlying permission checks use the invoking user rather than the view owner. Check the installed PostgreSQL version and understand its implications before relying on it.
- `WITH CHECK OPTION` on an updatable view prevents inserts or updates through that view from creating rows that no longer satisfy the view condition.

Example:

```sql
CREATE VIEW app.active_customers AS
SELECT customer_id, email, is_active
FROM app.customers
WHERE is_active = TRUE
WITH LOCAL CHECK OPTION;
```

`LOCAL` checks the condition of this view. `CASCADED` checks applicable conditions of underlying views as well. The check option is for automatically updatable views.

### 2.9 When should you use a view?

Use a view when you want a reusable query interface, a simplified reporting layer, consistent joins/calculations, or a restricted column projection. Do not expect a normal view to cache results or automatically make a slow query fast.

---

## 3. Materialized Views

Folder: `02-Materialized-Views/MaterializedViews.sql`

### 3.1 What is a materialized view?

A **materialized view** stores the result of a query physically. Unlike a normal view, querying it reads the stored result rather than rerunning the defining query each time. The stored result can become stale when its source tables change.

It is useful for expensive reports, dashboards, and analytical summaries where a controlled refresh schedule is acceptable.

### 3.2 Create a materialized view

```sql
CREATE MATERIALIZED VIEW reporting.monthly_sales AS
SELECT
    date_trunc('month', order_date)::date AS sales_month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue
FROM app.orders
GROUP BY date_trunc('month', order_date)::date;
```

Query it:

```sql
SELECT *
FROM reporting.monthly_sales
ORDER BY sales_month;
```

The result reflects the source data at the time the materialized view was created or last refreshed.

### 3.3 Refreshing the stored result

```sql
REFRESH MATERIALIZED VIEW reporting.monthly_sales;
```

A regular refresh recomputes the query result and replaces the stored contents. It can require significant work and can block concurrent reads of the materialized view while the refresh is running.

### 3.4 Concurrent refresh

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY reporting.monthly_sales;
```

`CONCURRENTLY` allows readers to continue reading the materialized view during the refresh, with additional work and resource requirements. PostgreSQL requires a qualifying **unique index** that covers all rows and uses ordinary columns (not a partial index or an expression index) for concurrent refresh. The materialized view must already be populated, and a concurrent refresh cannot run inside a transaction block.

Example qualifying index:

```sql
CREATE UNIQUE INDEX monthly_sales_month_uq
ON reporting.monthly_sales (sales_month);
```

This index is valid only if `sales_month` is unique in the materialized result, as it is in this monthly grouping.

### 3.5 Indexing materialized views

Materialized views can have indexes just like tables:

```sql
CREATE INDEX monthly_sales_revenue_idx
ON reporting.monthly_sales (revenue DESC);
```

Indexes can speed up lookups and sorting, but they consume storage and add work during refresh. Create indexes based on actual query patterns.

### 3.6 Materialized view versus normal view

| Feature | Normal view | Materialized view |
|---|---|---|
| Stores query definition | Yes | Yes |
| Stores query result | No separate result copy | Yes |
| Reads latest committed base data when queried | Normally yes | Not until refreshed |
| Refresh required | No | Yes, to update stored result |
| Can be indexed directly | No | Yes |
| Best suited for | Abstraction and reusable queries | Expensive repeated reads and reporting snapshots |

### 3.7 Refresh strategy

A refresh policy is a business and operational decision. Consider:

1. How stale may the report be: seconds, minutes, hours, or a day?
2. How expensive is the defining query?
3. How much load can refresh add to the server?
4. Do users need continuous reads during refresh?
5. Can the refresh be run by an external scheduler or an approved PostgreSQL scheduling extension?

PostgreSQL does not automatically refresh a materialized view whenever its source table changes. A refresh must be explicitly initiated or scheduled.

### 3.8 Limitations and cautions

- Data is stale between refreshes.
- Refreshing can consume CPU, memory, I/O, and locks.
- A materialized view is not a substitute for sound base-table design or indexes.
- `REFRESH MATERIALIZED VIEW CONCURRENTLY` has stricter requirements than a normal refresh.
- Refresh operations should be monitored and tested with realistic data volumes.

---

## 4. Functions

Folder: `03-Functions/Functions.sql`

### 4.1 What is a function?

A **function** is a named database routine that can accept parameters and return a value, a row, or a set of rows. PostgreSQL functions are invoked as part of an expression or query, for example in `SELECT`, a `WHERE` clause, or a `FROM` clause depending on the return type.

Functions are useful for reusable calculations, validation, data transformations, and queryable routines.

### 4.2 Function anatomy

A PL/pgSQL function commonly has this structure:

```sql
CREATE OR REPLACE FUNCTION function_name(parameter_name data_type)
RETURNS return_data_type
LANGUAGE plpgsql
AS $$
DECLARE
    -- Local variable declarations
BEGIN
    -- Statements
    RETURN expression;
END;
$$;
```

- `CREATE OR REPLACE FUNCTION`: creates or replaces a function definition, subject to compatibility and dependency rules.
- Parameters: input values supplied by the caller.
- `RETURNS`: declares the result type.
- `LANGUAGE plpgsql`: selects PL/pgSQL.
- `DECLARE`: optional local variable section.
- `BEGIN ... END`: procedural body; these are PL/pgSQL block delimiters, not transaction commands.
- `RETURN`: returns the function result.
- `$$`: dollar-quoting delimiter for the function body; a tagged delimiter such as `$function$` can also be used.

### 4.3 A simple scalar function

```sql
CREATE OR REPLACE FUNCTION calculate_gst(amount NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT amount * 0.18;
$$;
```

Call it:

```sql
SELECT calculate_gst(1000) AS gst_amount;
```

This example uses `LANGUAGE sql` because the function is a single SQL expression. `IMMUTABLE` declares that the result depends only on its arguments and does not change for the same inputs. Only use volatility labels when they are genuinely true.

### 4.4 PL/pgSQL function with variables

```sql
CREATE OR REPLACE FUNCTION calculate_order_total(
    p_subtotal NUMERIC,
    p_tax_rate NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_tax NUMERIC;
    v_total NUMERIC;
BEGIN
    v_tax := p_subtotal * p_tax_rate;
    v_total := p_subtotal + v_tax;
    RETURN v_total;
END;
$$;
```

```sql
SELECT calculate_order_total(1000, 0.18);
```

Assignment in PL/pgSQL uses `:=` (and `=` is also accepted in assignment contexts). A semicolon terminates each procedural statement.

### 4.5 Function parameters

PostgreSQL supports parameter modes:

- `IN`: input parameter; the default.
- `OUT`: output parameter.
- `INOUT`: input and output parameter.
- `VARIADIC`: accepts a variable number of arguments of a compatible array element type.

Example with named input parameters:

```sql
CREATE OR REPLACE FUNCTION full_name(
    p_first_name TEXT,
    p_last_name TEXT
)
RETURNS TEXT
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT concat_ws(' ', p_first_name, p_last_name);
$$;
```

Call with positional or named notation:

```sql
SELECT full_name('Asha', 'Shah');

SELECT full_name(
    p_last_name => 'Shah',
    p_first_name => 'Asha'
);
```

Named notation is useful when a function has several parameters or defaults.

### 4.6 Default parameter values

```sql
CREATE OR REPLACE FUNCTION apply_discount(
    p_amount NUMERIC,
    p_discount_rate NUMERIC DEFAULT 0.10
)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT p_amount * (1 - p_discount_rate);
$$;
```

```sql
SELECT apply_discount(500);       -- Uses 10% discount
SELECT apply_discount(500, 0.20); -- Uses 20% discount
```

Parameters with defaults must follow parameters without defaults in the declaration. Defaults can affect function overload resolution; avoid confusing signatures.

### 4.7 Returning rows and sets

A function can return a declared table shape:

```sql
CREATE OR REPLACE FUNCTION orders_for_customer(p_customer_id BIGINT)
RETURNS TABLE (
    order_id BIGINT,
    order_date DATE,
    total_amount NUMERIC
)
LANGUAGE sql
STABLE
AS $$
    SELECT o.order_id, o.order_date, o.total_amount
    FROM app.orders AS o
    WHERE o.customer_id = p_customer_id;
$$;
```

Use it in `FROM`:

```sql
SELECT *
FROM orders_for_customer(42)
ORDER BY order_date DESC;
```

`RETURNS TABLE` is a convenient form of a set-returning function with named output columns.

### 4.8 `RETURN`, `RETURN NEXT`, and `RETURN QUERY`

In PL/pgSQL:

- `RETURN expression;` returns a scalar or composite result and ends the function.
- `RETURN NEXT expression;` appends one result row to a set-returning function but does not immediately end execution.
- `RETURN QUERY SELECT ...;` appends the rows from a query to a set-returning function's result.
- `RETURN QUERY EXECUTE ...;` can append the result of dynamically executed SQL. Dynamic SQL must be constructed safely.

Example:

```sql
CREATE OR REPLACE FUNCTION numbers_up_to(p_max INTEGER)
RETURNS SETOF INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_number INTEGER;
BEGIN
    FOR v_number IN 1..p_max LOOP
        RETURN NEXT v_number;
    END LOOP;
    RETURN;
END;
$$;
```

```sql
SELECT * FROM numbers_up_to(5);
```

For many row-returning tasks, a plain SQL function or a set-based query is simpler and faster than a procedural loop.

### 4.9 Variables and `SELECT INTO`

```sql
CREATE OR REPLACE FUNCTION customer_order_count(p_customer_id BIGINT)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    v_count BIGINT;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM app.orders
    WHERE customer_id = p_customer_id;

    RETURN v_count;
END;
$$;
```

In PL/pgSQL, `SELECT ... INTO variable` assigns query output to a variable. This is different from SQL's table-creation form `SELECT ... INTO new_table` used by some SQL systems; in PostgreSQL, table creation with query results is a separate SQL feature and should not be confused with PL/pgSQL variable assignment.

For a query expected to return at most one row, `INTO STRICT` raises an error if it returns no rows or more than one row:

```sql
SELECT email
INTO STRICT v_email
FROM app.customers
WHERE customer_id = p_customer_id;
```

Without `STRICT`, no row assigns NULLs and more than one row assigns one row (which is not a deterministic selection unless the query defines ordering and limiting). Use a primary key or explicit `LIMIT 1` where appropriate.

### 4.10 Control flow in PL/pgSQL

**IF / ELSIF / ELSE**

```sql
IF p_amount < 0 THEN
    RAISE EXCEPTION 'Amount cannot be negative';
ELSIF p_amount = 0 THEN
    RETURN 0;
ELSE
    RETURN p_amount * 1.18;
END IF;
```

**CASE**

```sql
CASE p_status
    WHEN 'paid' THEN v_label := 'Completed';
    WHEN 'pending' THEN v_label := 'Awaiting payment';
    ELSE v_label := 'Other';
END CASE;
```

**Loops**

```sql
LOOP
    -- Statements
    EXIT WHEN some_condition;
END LOOP;
```

```sql
WHILE v_counter <= 5 LOOP
    v_counter := v_counter + 1;
END LOOP;
```

```sql
FOR v_counter IN 1..5 LOOP
    -- Repeats for each integer in the range
END LOOP;
```

Use loops when the task is inherently procedural. For data transformations, prefer a single set-based `INSERT ... SELECT`, `UPDATE`, or other SQL statement when possible.

### 4.11 Function volatility categories

PostgreSQL asks the function author to declare how a function behaves with respect to the database and its inputs:

| Category | Meaning | Typical example |
|---|---|---|
| `IMMUTABLE` | Same result for same arguments; does not depend on changing database or external state | Pure arithmetic calculation |
| `STABLE` | Same result for the same arguments within a single statement, but may depend on database state | Read-only lookup function |
| `VOLATILE` | May change within a statement or have side effects | Function using random values or changing data |

`VOLATILE` is the default. Do not mark a function `IMMUTABLE` merely to try to make it faster. Incorrect volatility declarations can produce wrong query results, especially with planning and indexes.

### 4.12 Other important function attributes

- `STRICT` (also called `RETURNS NULL ON NULL INPUT`): PostgreSQL does not execute the function when an input argument is NULL; it returns NULL instead. Use only when that is the correct meaning.
- `CALLED ON NULL INPUT`: default behaviour; the function is called even if arguments are NULL.
- `PARALLEL SAFE`, `PARALLEL RESTRICTED`, `PARALLEL UNSAFE`: describe whether the function can safely participate in parallel query execution. Incorrect declarations can compromise correctness.
- `SECURITY INVOKER`: default; checks privileges using the calling user.
- `SECURITY DEFINER`: executes with the function owner's privileges. This is security-sensitive and requires careful control of `search_path`, object qualification, ownership, and execute privileges.

### 4.13 Function versus expression or application code

A database function is valuable when logic should be reusable close to the data or consistently available to multiple callers. It is not automatically the best place for every business rule. Consider testability, version control, portability, permissions, observability, and whether the same logic must also run outside PostgreSQL.

### 4.14 Dropping a function

PostgreSQL identifies functions by name and input argument types. Overloaded functions can share a name:

```sql
DROP FUNCTION IF EXISTS calculate_gst(NUMERIC);
```

The argument types in the drop signature matter. Inspect dependencies before using `CASCADE`.

---

## 5. Stored Procedures

Folder: `04-Stored-Procedures/StoredProcedures.sql`

### 5.1 What is a stored procedure?

A **stored procedure** is a named routine created with `CREATE PROCEDURE` and invoked using `CALL`. It is intended for performing operations, often a sequence of database changes, rather than returning a value as a function does.

PostgreSQL added SQL procedures in version 11. Procedures can use `IN`, `OUT`, and `INOUT` parameters. A procedure does not use a `RETURNS` clause like a function; output parameters can return values to the caller.

### 5.2 Creating a basic procedure

```sql
CREATE OR REPLACE PROCEDURE mark_old_orders_reviewed(p_cutoff_date DATE)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE app.orders
    SET review_status = 'reviewed'
    WHERE order_date < p_cutoff_date
      AND review_status = 'pending';
END;
$$;
```

Call it:

```sql
CALL mark_old_orders_reviewed(DATE '2025-01-01');
```

The procedure executes the update. If called in a transaction, its changes participate in that transaction.

### 5.3 Procedure with output parameters

```sql
CREATE OR REPLACE PROCEDURE count_customer_orders(
    IN p_customer_id BIGINT,
    OUT p_order_count BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT COUNT(*)
    INTO p_order_count
    FROM app.orders
    WHERE customer_id = p_customer_id;
END;
$$;
```

Call it with an output placeholder:

```sql
CALL count_customer_orders(42, NULL);
```

The client displays the output parameter value as the result of the `CALL`.

### 5.4 Function versus procedure

| Question | Function | Procedure |
|---|---|---|
| Creation command | `CREATE FUNCTION` | `CREATE PROCEDURE` |
| Invocation | Used in expressions/queries or `SELECT` | `CALL` |
| Declared return value | Yes, with `RETURNS` | No `RETURNS` clause; can use output parameters |
| Typical purpose | Compute or return data | Carry out an operation or workflow |
| Transaction control inside routine | Not permitted to commit/rollback the surrounding transaction | Permitted in eligible procedure calls, subject to restrictions |

A procedure may be called from a client transaction, and it may also perform transaction control in certain contexts. Transaction control is restricted: for example, it cannot be performed when the `CALL` is itself inside an explicit transaction block, and there are restrictions on nested calls and exception blocks. Do not assume every procedure can commit independently in every calling context.

### 5.5 Transaction control inside a procedure

A simplified illustration:

```sql
CREATE OR REPLACE PROCEDURE process_batch()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO app.audit_log(message)
    VALUES ('Batch started');

    -- More batch work here

    COMMIT;

    INSERT INTO app.audit_log(message)
    VALUES ('Next transaction started');
END;
$$;
```

This kind of procedure must be invoked in a context where PostgreSQL permits transaction control, such as a top-level `CALL` that is not inside an explicit transaction block. It is not suitable as a generic snippet to paste inside `BEGIN ... COMMIT` in a SQL editor. Test transaction behaviour in the actual client and call context.

### 5.6 When to use procedures

- Multi-step data maintenance or batch operations.
- Administrative routines that perform actions rather than return a query result.
- Operations that need a controlled database-side interface.
- Workflows where supported transaction control is useful.

For a reusable calculation or query result, a function is often the better fit.

### 5.7 Dropping a procedure

```sql
DROP PROCEDURE IF EXISTS mark_old_orders_reviewed(DATE);
```

As with functions, the identity includes the input argument types. Review dependent objects and permissions before making changes.

---

## 6. Exception Handling

Folder: `05-Exception-Handling/ExceptionHandling.sql`

### 6.1 What is an exception?

An **exception** is an error or exceptional condition raised while a statement or routine executes. PL/pgSQL provides an `EXCEPTION` section to catch selected errors and define how the routine responds.

Exception handling can make routines more robust, but it should not be used to hide programming errors or silently ignore failed operations.

### 6.2 Basic structure

```sql
DO $$
BEGIN
    -- Statements that may fail
EXCEPTION
    WHEN division_by_zero THEN
        RAISE NOTICE 'Cannot divide by zero';
END;
$$;
```

The `DO` command runs an anonymous procedural code block. It is useful for one-off procedural tasks and demonstrations; reusable logic should generally be placed in a function or procedure.

### 6.3 Handling a specific exception

```sql
DO $$
DECLARE
    v_result NUMERIC;
BEGIN
    v_result := 100 / 0;
    RAISE NOTICE 'Result: %', v_result;
EXCEPTION
    WHEN division_by_zero THEN
        RAISE NOTICE 'The denominator must not be zero.';
END;
$$;
```

Specific conditions are clearer than a broad catch-all. PostgreSQL provides condition names and SQLSTATE codes for errors.

### 6.4 Handling multiple conditions

```sql
DO $$
BEGIN
    -- Work that may raise different errors
    PERFORM 10 / 0;
EXCEPTION
    WHEN division_by_zero THEN
        RAISE NOTICE 'Division by zero occurred';
    WHEN unique_violation THEN
        RAISE NOTICE 'A duplicate value was attempted';
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'A referenced row does not exist';
END;
$$;
```

Only the matching handler is executed for a given exception. The handler can use `RAISE` to report, rethrow, or raise a new error.

### 6.5 `RAISE` levels

PL/pgSQL supports message levels including:

- `DEBUG`
- `LOG`
- `INFO`
- `NOTICE`
- `WARNING`
- `EXCEPTION`

`RAISE EXCEPTION` raises an error and aborts the current transaction or subtransaction unless handled by an enclosing block. `NOTICE` and `WARNING` report messages but do not themselves abort the statement.

```sql
RAISE NOTICE 'Customer ID: %', p_customer_id;
RAISE WARNING 'Unexpected status: %', p_status;
RAISE EXCEPTION 'Invalid amount: %', p_amount;
```

`%` placeholders are replaced by supplied values. Use `USING` to attach structured error details:

```sql
RAISE EXCEPTION 'Invalid order amount'
    USING ERRCODE = '22003',
          DETAIL = 'The amount must be greater than or equal to zero.',
          HINT = 'Check the supplied amount before retrying.';
```

Use appropriate SQLSTATE codes. PostgreSQL's predefined codes are documented; custom codes should follow SQLSTATE rules and should not conflict with reserved categories.

### 6.6 Rethrowing an exception

Inside an exception handler:

```sql
EXCEPTION
    WHEN OTHERS THEN
        RAISE;
```

A bare `RAISE;` rethrows the currently handled exception. This is useful when you want to log or perform limited handling but still let the caller know the operation failed.

`WHEN OTHERS` catches most errors but does not catch every possible condition (for example, query cancellation and assertion failures are excluded). Prefer specific handlers where possible.

### 6.7 Diagnostics

Inside an exception handler, `GET STACKED DIAGNOSTICS` can retrieve details about the error:

```sql
DECLARE
    v_message TEXT;
    v_detail TEXT;
    v_state TEXT;
BEGIN
    -- Work
EXCEPTION
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            v_message = MESSAGE_TEXT,
            v_detail = PG_EXCEPTION_DETAIL,
            v_state = RETURNED_SQLSTATE;

        RAISE NOTICE 'SQLSTATE: %, message: %, detail: %',
            v_state, v_message, v_detail;
        RAISE;
END;
```

Common diagnostic fields include `MESSAGE_TEXT`, `PG_EXCEPTION_DETAIL`, `PG_EXCEPTION_HINT`, `RETURNED_SQLSTATE`, and `PG_EXCEPTION_CONTEXT`.

### 6.8 Exception blocks and subtransactions

A PL/pgSQL block with an `EXCEPTION` clause establishes a subtransaction-like boundary. If an error occurs in that block, persistent database changes made within that block are rolled back before the matching handler runs. Changes made before entering the block are not automatically rolled back by that block.

This has performance implications. Avoid wrapping every ordinary statement in an exception block. Use constraints and predictable validation first; catch exceptions where recovery or a better error message is genuinely needed.

### 6.9 Example: safe insert with duplicate handling

```sql
CREATE OR REPLACE FUNCTION add_customer(
    p_email TEXT,
    p_name TEXT
)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO app.customers(email, full_name)
    VALUES (p_email, p_name);

    RETURN 'Customer created';
EXCEPTION
    WHEN unique_violation THEN
        RETURN 'A customer with this email already exists';
END;
$$;
```

This illustrates catching a uniqueness violation. In real systems, `INSERT ... ON CONFLICT` is often a clearer and more efficient way to handle expected duplicate-key cases. Do not use exceptions as routine branching when a conflict clause can express the intended behaviour.

### 6.10 Exception handling best practices

1. Prefer database constraints for data integrity.
2. Validate predictable invalid input before performing work.
3. Catch specific errors rather than using `WHEN OTHERS` everywhere.
4. Do not swallow errors without logging, returning a meaningful status, or rethrowing.
5. Keep exception blocks narrow.
6. Avoid returning success messages after a partially failed operation.
7. Remember that the client may display notices and errors differently.

---

## 7. Triggers

Folder: `06-Triggers/Triggers.sql` (supplementary topic)

### 7.1 What is a trigger?

A **trigger** is a database rule that automatically invokes a trigger function when a specified event occurs on a table, view, or other supported object. Common table events include `INSERT`, `UPDATE`, and `DELETE`.

A trigger is not itself a PL/pgSQL function. In PostgreSQL, a row-level or statement-level trigger executes a function that returns the special type `trigger` (or `event_trigger` for event triggers).

Triggers are useful for auditing, maintaining derived values, enforcing complex cross-row rules where appropriate, and reacting automatically to data changes.

### 7.2 Trigger timing

- `BEFORE`: runs before the row operation. A row-level `BEFORE` trigger can modify `NEW` or return `NULL` to skip the row operation.
- `AFTER`: runs after the row operation and its constraints have been checked. Useful for audit or follow-up work.
- `INSTEAD OF`: used on views to replace an attempted operation with custom logic; these are row-level view triggers.

### 7.3 Row-level versus statement-level

- `FOR EACH ROW`: fires once for every affected row.
- `FOR EACH STATEMENT`: fires once for the statement, even if it affects zero rows.

For example, an update that changes 100 rows invokes a row-level trigger 100 times, but a statement-level trigger once.

### 7.4 Trigger function example: update timestamp

Assume a table has an `updated_at TIMESTAMPTZ` column.

```sql
CREATE OR REPLACE FUNCTION app.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;
```

Create the trigger:

```sql
CREATE TRIGGER customers_set_updated_at
BEFORE UPDATE ON app.customers
FOR EACH ROW
EXECUTE FUNCTION app.set_updated_at();
```

When a customer row is updated, the trigger sets the new timestamp. `NEW` represents the row after the proposed change; `OLD` represents the previous row version.

### 7.5 `OLD` and `NEW`

| Operation | `OLD` available? | `NEW` available? |
|---|---:|---:|
| INSERT | No | Yes |
| UPDATE | Yes | Yes |
| DELETE | Yes | No |

A trigger function should use the record that applies to its event. Referencing `OLD` during an insert or `NEW` during a delete is not meaningful.

### 7.6 Trigger function example: audit changes

A simple audit table:

```sql
CREATE TABLE app.customer_audit (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    operation TEXT NOT NULL,
    old_email TEXT,
    new_email TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

Trigger function:

```sql
CREATE OR REPLACE FUNCTION app.audit_customer_email()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND OLD.email IS DISTINCT FROM NEW.email THEN
        INSERT INTO app.customer_audit (
            customer_id, operation, old_email, new_email
        )
        VALUES (
            NEW.customer_id, TG_OP, OLD.email, NEW.email
        );
    END IF;

    RETURN NEW;
END;
$$;
```

Trigger:

```sql
CREATE TRIGGER customers_email_audit
AFTER UPDATE OF email ON app.customers
FOR EACH ROW
EXECUTE FUNCTION app.audit_customer_email();
```

`IS DISTINCT FROM` compares values while treating NULL as a comparable value, unlike ordinary `<>` which yields UNKNOWN when either side is NULL.

### 7.7 Trigger variables and metadata

PostgreSQL provides special trigger variables, including:

- `TG_OP`: operation such as `INSERT`, `UPDATE`, or `DELETE`.
- `TG_TABLE_NAME`: table name that caused the trigger.
- `TG_TABLE_SCHEMA`: schema name.
- `TG_WHEN`: `BEFORE`, `AFTER`, or `INSTEAD OF`.
- `TG_LEVEL`: `ROW` or `STATEMENT`.
- `TG_NARGS` and `TG_ARGV`: number and values of arguments supplied in the trigger definition.
- `OLD` and `NEW`: row records when applicable.

A trigger can be defined with arguments:

```sql
CREATE TRIGGER example_trigger
AFTER INSERT ON app.orders
FOR EACH ROW
EXECUTE FUNCTION app.some_trigger_function('argument_one', 'argument_two');
```

Inside the function, access them through `TG_ARGV[0]`, `TG_ARGV[1]`, and so on. Trigger arguments are text; cast and validate them when needed.

### 7.8 Returning values from trigger functions

For row-level `BEFORE` triggers:

- Return `NEW` to allow an insert or update to proceed with the possibly modified row.
- Return `OLD` for a `BEFORE DELETE` trigger when allowing the delete to proceed.
- Return `NULL` to skip the operation for that row.

For `AFTER` triggers, the return value is ignored. Statement-level triggers also do not use a row return value in the same way.

### 7.9 Creating, replacing, disabling, and dropping triggers

```sql
ALTER TABLE app.customers DISABLE TRIGGER customers_set_updated_at;
ALTER TABLE app.customers ENABLE TRIGGER customers_set_updated_at;
DROP TRIGGER IF EXISTS customers_set_updated_at ON app.customers;
```

Disabling triggers can bypass application logic and, depending on which triggers are disabled and by whom, can undermine integrity or replication behaviour. Use administrative permissions and controlled maintenance procedures.

### 7.10 Trigger ordering and recursion

PostgreSQL fires triggers of the same kind for the same event in alphabetical name order. A trigger that updates the same table can cause another trigger to fire, potentially creating recursion or repeated work. Design trigger logic to avoid unintended recursive changes.

### 7.11 Constraint triggers and deferred checks

PostgreSQL supports constraint triggers, which are `AFTER ROW` triggers that can be deferred to the end of a transaction when declared appropriately. They can support specialised integrity rules that cannot be expressed as ordinary constraints. Prefer built-in `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, and exclusion constraints whenever they can express the rule.

### 7.12 Trigger cautions

- Triggers make side effects less visible to application developers.
- A slow trigger makes the triggering insert/update/delete slow.
- Row-level triggers can multiply work for bulk statements.
- Trigger order and interactions can be difficult to reason about.
- Audit triggers should consider who can alter or disable them.
- Avoid duplicating business logic across triggers and application code.
- Document trigger side effects and test rollback behaviour.

---

## 8. Scheduled Tasks

Folder: `07-Scheduled-Tasks/ScheduledTasks.md` (supplementary topic)

### 8.1 What is a scheduled task?

A **scheduled task** is work configured to run automatically at a particular time or interval. Examples include refreshing a materialized view every hour, deleting expired temporary records each night, or running a maintenance procedure after business hours.

Scheduling is not the same thing as a trigger:

- A trigger reacts to a database event such as a row insert or update.
- A scheduled task runs according to time or a calendar-like schedule.

### 8.2 Important PostgreSQL distinction

MySQL has a built-in **Event Scheduler** with `CREATE EVENT`. PostgreSQL does **not** provide an equivalent built-in `CREATE EVENT` statement in core SQL. A MySQL `CREATE EVENT ... ON SCHEDULE` example cannot be copied directly into PostgreSQL.

PostgreSQL scheduled work is commonly handled using:

1. An operating-system scheduler such as `cron` or Windows Task Scheduler, invoking `psql` or an application script.
2. A PostgreSQL extension such as `pg_cron`, if it is installed and enabled by the database administrator and supported by the hosting provider.
3. An external workflow/orchestration service that connects to PostgreSQL and runs approved SQL or calls a procedure.

The supplementary course's MySQL Event Scheduler concept is useful to understand, but its MySQL syntax is not PostgreSQL syntax.

### 8.3 Option A: operating-system scheduler

A scheduled script can run `psql` and execute a SQL file. Conceptual example on a Unix-like system:

```bash
psql "host=localhost dbname=company_db user=report_user" \
  -v ON_ERROR_STOP=1 \
  -f /path/to/refresh_reports.sql
```

The SQL file might contain:

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY reporting.monthly_sales;
```

The scheduler (for example, cron) controls when the command runs. Store credentials securely using an appropriate `.pgpass` file, service file, secret manager, or platform-approved mechanism. Do not place passwords directly in scripts, source control, or command histories.

On Windows, Task Scheduler can launch a PowerShell script or `psql.exe` with the required arguments. Protect the script and credentials with appropriate file-system permissions.

### 8.4 Option B: `pg_cron` extension

`pg_cron` is a PostgreSQL extension that provides cron-like scheduling inside PostgreSQL. It is not part of PostgreSQL core and may not be available on every managed database service.

If installed and configured by an administrator, a job can be scheduled with syntax similar to:

```sql
SELECT cron.schedule(
    'refresh-monthly-sales',
    '0 * * * *',
    $$REFRESH MATERIALIZED VIEW reporting.monthly_sales$$
);
```

This example schedules a refresh at the start of every hour. The exact setup, permissions, job database, connection behaviour, and supported features depend on the installed `pg_cron` version and server configuration. Do not assume that running `CREATE EXTENSION pg_cron;` alone is sufficient; server-level configuration may be required.

Inspect scheduled jobs using the extension's documented catalog views/tables for the installed version. Manage, unschedule, and monitor jobs according to that version's documentation.

### 8.5 Cron expression basics

A common five-field cron expression is:

```text
minute hour day-of-month month day-of-week
```

Examples:

| Expression | Common meaning |
|---|---|
| `0 * * * *` | At minute 0 of every hour |
| `*/15 * * * *` | Every 15 minutes |
| `30 2 * * *` | Every day at 02:30 |
| `0 8 * * 1` | At 08:00 on Monday (implementation-specific day numbering conventions should be checked) |
| `0 0 1 * *` | At midnight on the first day of each month |

Cron dialects can differ in details, especially around day-of-week numbering, time zones, daylight-saving transitions, and special characters. Check the scheduler's documentation rather than assuming every scheduler interprets expressions identically.

### 8.6 Designing reliable scheduled jobs

A reliable scheduled job should consider:

- **Idempotency:** rerunning the same job should not accidentally duplicate or corrupt work.
- **Failure visibility:** record exit status, error output, start time, end time, and affected rows where appropriate.
- **Concurrency:** prevent overlapping runs if a previous run has not finished.
- **Timeouts:** decide what happens when a job takes too long.
- **Retries:** retry transient failures safely, not every error indiscriminately.
- **Permissions:** run with a least-privilege database role.
- **Time zone:** explicitly define the intended time zone and handle daylight-saving changes.
- **Monitoring:** alert when expected runs are missed or fail.
- **Retention:** clean up old job logs according to policy.

### 8.7 Scheduled task versus trigger versus procedure

A procedure contains the operation. A scheduler decides when to call it. A trigger reacts to a data event. These features can work together, but they solve different problems.

For example, a nightly scheduler may call a maintenance procedure; a row trigger may separately write an audit record when an order changes.

---

## 9. Choosing the Right Database Object

| Requirement | Usually consider | Reason |
|---|---|---|
| Reuse a query without storing its result | View | Named query interface |
| Reuse an expensive query result | Materialized view | Stores a snapshot that can be refreshed |
| Return a calculated value or queryable rows | Function | Callable in SQL expressions or `FROM` |
| Perform a database operation through `CALL` | Procedure | Designed for actions and workflows |
| React automatically to row changes | Trigger | Event-driven database behaviour |
| Run an operation at a time/interval | Scheduler + procedure/script | Time-driven execution |
| Reject invalid data | Constraints first | Declarative and visible integrity rules |
| Enforce complex multi-step validation | Carefully designed function/procedure or trigger | Use only when simpler constraints are insufficient |

### 9.1 Decision questions

1. Do you need a query result or an action? A function commonly returns; a procedure commonly performs.
2. Must the result be fresh on every read? Use a normal view or direct query. If a snapshot is acceptable, consider a materialized view.
3. What causes execution: a data change or the clock? A trigger reacts to an event; a scheduler reacts to time.
4. Can a declarative constraint solve the integrity requirement? Prefer the constraint over procedural code.
5. Who owns and executes the object? Design privileges before deployment.

---

## 10. Security, Performance, and Maintainability

### 10.1 Least privilege

Grant only the access that a user or application needs. PostgreSQL supports object-level privileges such as `SELECT`, `INSERT`, `UPDATE`, `DELETE`, and `EXECUTE` where applicable.

Examples:

```sql
GRANT SELECT ON reporting.active_customers TO analyst_role;
GRANT EXECUTE ON FUNCTION reporting.customer_order_count(BIGINT) TO analyst_role;
```

The role must already exist, and the object signatures must match. Avoid granting broad privileges such as superuser or unrestricted schema creation for ordinary application accounts.

### 10.2 `SECURITY DEFINER` precautions

A `SECURITY DEFINER` function runs with its owner's privileges. This can be useful for a carefully designed controlled operation, but it can create privilege-escalation vulnerabilities if untrusted users can influence object resolution or dynamic SQL.

- Set a safe, controlled `search_path` in the function definition.
- Schema-qualify referenced objects.
- Revoke default `PUBLIC` execute access where appropriate and grant only to intended roles.
- Avoid unsafe dynamic SQL and validate identifiers.
- Keep the owner role narrowly privileged.
- Review all changes to the function body and its dependencies.

Example pattern (adapt roles and schemas to the environment):

```sql
CREATE OR REPLACE FUNCTION secure_schema.some_operation()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, secure_schema
AS $$
BEGIN
    -- Use schema-qualified application objects where practical.
    NULL;
END;
$$;

REVOKE ALL ON FUNCTION secure_schema.some_operation() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION secure_schema.some_operation() TO approved_role;
```

This is a pattern to study, not a complete security review. The function owner, schema privileges, object ownership, and caller roles all matter.

### 10.3 Avoid SQL injection in dynamic SQL

When dynamic SQL is necessary in PL/pgSQL, use `EXECUTE` with parameters for data values and `format()` with `%I` for identifiers:

```sql
EXECUTE format(
    'SELECT count(*) FROM %I.%I WHERE status = $1',
    p_schema_name,
    p_table_name
)
INTO v_count
USING p_status;
```

- `%I` safely quotes an SQL identifier.
- `USING` passes data values as parameters.
- Do not concatenate untrusted input directly into SQL text.
- Parameters cannot stand in for table or column names; identifiers need safe quoting and validation.

### 10.4 Performance principles

- Prefer set-based SQL over row-by-row loops for large data operations.
- Index materialized views based on actual access patterns.
- Measure query plans with `EXPLAIN` and, where safe, `EXPLAIN (ANALYZE, BUFFERS)`.
- Remember that `EXPLAIN ANALYZE` executes the statement; use caution with data-changing statements.
- Keep trigger functions small and efficient.
- Avoid unnecessary refreshes of large materialized views.
- Avoid expensive repeated lookups inside loops when a join can do the work.
- Do not mislabel function volatility or parallel safety.

### 10.5 Version control and deployment

Keep database definitions in source control as SQL migration or setup scripts. A safe deployment process should:

1. Review the change.
2. Test on a development database.
3. Check dependencies and privileges.
4. Apply through a repeatable migration process.
5. Verify the object definition and behaviour.
6. Monitor errors and performance after deployment.
7. Have a rollback or forward-fix plan.

`CREATE OR REPLACE` does not mean every schema change is risk-free. Changes to return types, output columns, signatures, dependencies, and permissions may require a planned migration.

---

## 11. Integrated Practice Example

This example connects a view, a materialized view, a function, a procedure, exception handling, a trigger, and the concept of scheduled refresh. It is a learning example; run it in a disposable practice database and adjust object names if you already have tables with these names.

### 11.1 Create a small schema and tables

```sql
CREATE SCHEMA IF NOT EXISTS practice_programming;

CREATE TABLE practice_programming.customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE practice_programming.orders (
    order_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL
        REFERENCES practice_programming.customers(customer_id),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0),
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'paid', 'cancelled'))
);
```

### 11.2 Insert sample rows

```sql
INSERT INTO practice_programming.customers (customer_name, email)
VALUES
    ('Asha Shah', 'asha@example.com'),
    ('Rohan Mehta', 'rohan@example.com'),
    ('Neha Patel', 'neha@example.com');

INSERT INTO practice_programming.orders
    (customer_id, order_date, total_amount, status)
VALUES
    (1, DATE '2026-01-05', 1200.00, 'paid'),
    (1, DATE '2026-02-12', 800.00, 'paid'),
    (2, DATE '2026-02-18', 1500.00, 'pending');
```

### 11.3 Create a normal reporting view

```sql
CREATE OR REPLACE VIEW practice_programming.customer_sales AS
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount) FILTER (WHERE o.status = 'paid'), 0) AS paid_total
FROM practice_programming.customers AS c
LEFT JOIN practice_programming.orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name;
```

```sql
SELECT *
FROM practice_programming.customer_sales
ORDER BY paid_total DESC;
```

### 11.4 Create a materialized monthly summary

```sql
CREATE MATERIALIZED VIEW practice_programming.monthly_revenue AS
SELECT
    date_trunc('month', order_date)::date AS month_start,
    SUM(total_amount) AS revenue
FROM practice_programming.orders
WHERE status = 'paid'
GROUP BY date_trunc('month', order_date)::date;

CREATE UNIQUE INDEX monthly_revenue_month_uq
ON practice_programming.monthly_revenue (month_start);
```

Refresh after adding or changing orders:

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY
    practice_programming.monthly_revenue;
```

### 11.5 Create a scalar function

```sql
CREATE OR REPLACE FUNCTION practice_programming.with_tax(
    p_amount NUMERIC,
    p_rate NUMERIC DEFAULT 0.18
)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT round(p_amount * (1 + p_rate), 2);
$$;
```

```sql
SELECT practice_programming.with_tax(1000);
```

### 11.6 Create a procedure to change an order status

```sql
CREATE OR REPLACE PROCEDURE practice_programming.set_order_status(
    p_order_id BIGINT,
    p_new_status TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_new_status NOT IN ('pending', 'paid', 'cancelled') THEN
        RAISE EXCEPTION 'Unsupported order status: %', p_new_status;
    END IF;

    UPDATE practice_programming.orders
    SET status = p_new_status
    WHERE order_id = p_order_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Order % does not exist', p_order_id;
    END IF;
END;
$$;
```

```sql
CALL practice_programming.set_order_status(3, 'paid');
```

`FOUND` is a PL/pgSQL status variable updated by statements such as `UPDATE`; it indicates whether the most recent relevant statement affected or returned a row. Check it immediately after the statement whose result you want to test.

### 11.7 Create an updated-at trigger

```sql
CREATE OR REPLACE FUNCTION practice_programming.update_customer_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER customers_update_timestamp
BEFORE UPDATE ON practice_programming.customers
FOR EACH ROW
EXECUTE FUNCTION practice_programming.update_customer_timestamp();
```

Test it:

```sql
UPDATE practice_programming.customers
SET customer_name = 'Asha S. Shah'
WHERE customer_id = 1;

SELECT customer_id, customer_name, updated_at
FROM practice_programming.customers
WHERE customer_id = 1;
```

### 11.8 Test exception handling

```sql
DO $$
BEGIN
    CALL practice_programming.set_order_status(9999, 'paid');
EXCEPTION
    WHEN raise_exception THEN
        RAISE NOTICE 'The procedure reported an invalid order or status.';
END;
$$;
```

This is a demonstration of catching a user-raised exception. In a real application, decide whether to catch the error in the database routine or let the application handle it. Avoid turning every failure into a generic success-like message.

### 11.9 Schedule the refresh

PostgreSQL core does not provide a built-in `CREATE EVENT` scheduler. To refresh this materialized view automatically, configure an approved scheduler (for example, operating-system Task Scheduler/cron, `pg_cron` where available, or an external workflow service) to run:

```sql
REFRESH MATERIALIZED VIEW CONCURRENTLY
    practice_programming.monthly_revenue;
```

The scheduler is configured outside this SQL script unless an extension such as `pg_cron` has been installed and configured.

---

## 12. Common Mistakes

| Mistake | Why it is wrong | Better approach |
|---|---|---|
| Expecting a normal view to cache rows | A standard view stores a query definition, not a result snapshot | Use a materialized view if a refreshable snapshot is needed |
| Expecting a materialized view to update automatically | Its data remains stale until refreshed | Define and monitor a refresh strategy |
| Running concurrent refresh without a qualifying unique index | PostgreSQL rejects it | Create a qualifying unique index and ensure the view is populated |
| Using `CREATE EVENT` in PostgreSQL | That is MySQL Event Scheduler syntax, not PostgreSQL core SQL | Use an external scheduler or configured extension such as `pg_cron` |
| Calling a procedure with `SELECT` | Procedures are invoked with `CALL` | Use `CALL procedure_name(...)` |
| Calling a function with `CALL` | Functions are invoked in SQL expressions/queries | Use `SELECT function_name(...)` or use it in a query |
| Assuming a function can commit | Functions execute within the calling transaction context | Use a procedure in an eligible context if transaction control is required |
| Catching every exception and ignoring it | Hides failures and can leave callers believing work succeeded | Catch specific errors and report or rethrow appropriately |
| Using a trigger for every business rule | Hidden side effects become difficult to maintain | Prefer constraints and explicit operations where possible |
| Forgetting `RETURN NEW` in a row-level `BEFORE` trigger | Can prevent the row operation if NULL is returned | Return the appropriate row record |
| Concatenating user input into dynamic SQL | Can allow SQL injection | Use `USING` for values and `format('%I', ...)` for identifiers |
| Marking every function `IMMUTABLE` | The declaration may be false and lead to incorrect results | Choose volatility based on actual behaviour |
| Using `SECURITY DEFINER` without hardening | Can expose elevated privileges | Set a safe `search_path`, qualify objects, restrict execution, and audit ownership |
| Creating a scheduled job without monitoring | Failures can remain unnoticed | Log, alert, and verify expected runs |

---

## 13. Practice Exercises

Use the integrated practice schema in Section 11, or create equivalent tables. Try each exercise before checking the solution outline.

### A. Views

1. Create a view that displays each customer and their email address only.
2. Create a view showing paid orders with order ID, customer ID, date, and amount.
3. Create a view showing each customer's number of orders, including customers with none.
4. Replace a view definition to include an additional column. Check whether the replacement is compatible with its existing column layout.
5. Explain why a view containing `GROUP BY` is not ordinarily automatically updatable.

### B. Materialized views

6. Create a materialized view summarising paid revenue by month.
7. Add a unique index that would qualify for concurrent refresh, assuming one row per month.
8. Insert another paid order. Explain why the materialized view does not immediately show it.
9. Refresh the materialized view and verify the new total.
10. Compare the operational trade-offs of normal and concurrent refresh.

### C. Functions

11. Write a function that accepts an amount and returns the amount after a 5% discount.
12. Write a function that returns the number of orders for a supplied customer ID.
13. Write a set-returning function that lists all paid orders for one customer.
14. Add a default tax-rate parameter to a function.
15. Decide whether a function that reads a table should be `IMMUTABLE`, `STABLE`, or `VOLATILE`, and explain why.

### D. Procedures and exception handling

16. Create a procedure that changes an order's status after validating the supplied status.
17. Make the procedure raise an exception if the order ID does not exist.
18. Add an output parameter that returns the number of rows affected, using a suitable design.
19. Catch a `unique_violation` in a small demonstration block.
20. Use `GET STACKED DIAGNOSTICS` to display the SQLSTATE and message text from an exception, then rethrow it.

### E. Triggers and scheduled tasks

21. Create a `BEFORE UPDATE` trigger that maintains an `updated_at` column.
22. Create an audit table and an `AFTER UPDATE` trigger that records an email change.
23. Explain the difference between `FOR EACH ROW` and `FOR EACH STATEMENT`.
24. Explain when a `BEFORE` trigger should return `NEW`, `OLD`, or `NULL`.
25. Describe two ways to schedule a PostgreSQL refresh and explain why MySQL `CREATE EVENT` syntax is not portable to PostgreSQL.

### Solution guidance

- **1–5:** Use `CREATE VIEW`, schema-qualified references, `LEFT JOIN`, `COUNT(child_primary_key)`, and inspect view updatability.
- **6–10:** Use `CREATE MATERIALIZED VIEW`, `date_trunc`, `CREATE UNIQUE INDEX`, and `REFRESH MATERIALIZED VIEW`.
- **11–15:** Use `CREATE FUNCTION`, `RETURNS`, `LANGUAGE sql` or `plpgsql`, `RETURN`, `RETURNS TABLE`, and correct volatility declarations.
- **16–20:** Use `CREATE PROCEDURE`, `CALL`, validation with `IF`, `RAISE EXCEPTION`, an output parameter, specific exception conditions, and `GET STACKED DIAGNOSTICS`.
- **21–25:** Create a trigger function returning `TRIGGER`, use `OLD`/`NEW`, choose the correct timing and granularity, and describe an external scheduler or `pg_cron`.

---

## 14. Quick Revision Sheet

### Views

```sql
CREATE VIEW schema.view_name AS SELECT ...;
CREATE OR REPLACE VIEW schema.view_name AS SELECT ...;
SELECT * FROM schema.view_name;
DROP VIEW IF EXISTS schema.view_name;
```

### Materialized views

```sql
CREATE MATERIALIZED VIEW schema.mv_name AS SELECT ...;
REFRESH MATERIALIZED VIEW schema.mv_name;
REFRESH MATERIALIZED VIEW CONCURRENTLY schema.mv_name;
```

Concurrent refresh requires a populated materialized view and a qualifying unique index; it cannot run inside a transaction block.

### Functions

```sql
CREATE OR REPLACE FUNCTION schema.function_name(p_value INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_value * 2;
END;
$$;

SELECT schema.function_name(5);
```

### Procedures

```sql
CREATE OR REPLACE PROCEDURE schema.procedure_name()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Perform an operation
END;
$$;

CALL schema.procedure_name();
```

### Exception handling

```sql
BEGIN
    -- Work
EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'Duplicate value';
    WHEN OTHERS THEN
        RAISE;
END;
```

### Triggers

```sql
CREATE OR REPLACE FUNCTION schema.trigger_function()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trigger_name
BEFORE UPDATE ON schema.table_name
FOR EACH ROW
EXECUTE FUNCTION schema.trigger_function();
```

### Scheduled tasks

- PostgreSQL core has no MySQL-style `CREATE EVENT` statement.
- Use an operating-system scheduler, configured `pg_cron` extension, or external orchestrator.
- Make jobs idempotent, monitored, permission-limited, and safe against overlapping runs.

### Key distinctions

- View = saved query definition.
- Materialized view = stored query result that must be refreshed.
- Function = invoked in a query/expression; returns a declared result.
- Procedure = invoked with `CALL`; performs an operation.
- Trigger = fires in response to a database event.
- Scheduled task = runs according to time.
- Constraint = preferred declarative mechanism for ordinary data integrity.

---

## 15. Completion Checklist

### Views
- [ ] I can explain what a normal view stores and how it is queried.
- [ ] I can create, replace, and drop a view.
- [ ] I understand view updatability and `WITH CHECK OPTION`.
- [ ] I can use a view to simplify joins and reporting queries.

### Materialized views
- [ ] I can explain why materialized-view data can become stale.
- [ ] I can create and query a materialized view.
- [ ] I can refresh it and explain concurrent refresh requirements.
- [ ] I understand the storage, indexing, and refresh trade-offs.

### Functions
- [ ] I understand function parameters and return types.
- [ ] I can write scalar and set-returning functions.
- [ ] I can use variables, `IF`, loops, and `RETURN` in PL/pgSQL.
- [ ] I understand volatility, strictness, and security attributes.

### Procedures
- [ ] I can create and invoke a procedure using `CALL`.
- [ ] I understand input and output parameters.
- [ ] I can explain the main differences between functions and procedures.
- [ ] I understand the restrictions on transaction control in procedures.

### Exception handling
- [ ] I can catch a specific exception.
- [ ] I can raise a notice, warning, or exception.
- [ ] I can rethrow an exception and inspect diagnostics.
- [ ] I know why broad silent exception handling is dangerous.

### Triggers
- [ ] I understand trigger timing and row/statement level.
- [ ] I can create a trigger function and attach a trigger.
- [ ] I understand `OLD`, `NEW`, and trigger return values.
- [ ] I know the maintenance and performance risks of triggers.

### Scheduled tasks
- [ ] I understand the difference between event-driven triggers and time-driven schedules.
- [ ] I know that PostgreSQL core does not use MySQL `CREATE EVENT` syntax.
- [ ] I can describe external scheduling and the `pg_cron` extension.
- [ ] I understand monitoring, permissions, idempotency, and overlap control.

---

**End of Folder 8 — Database Objects and Programming.**
