# Advanced SQL — Complete Study Notes

> **Purpose:** A structured learning and revision reference for the topics in this folder. All runnable SQL examples use **PostgreSQL** syntax.
>
> **Folder coverage:** Common Table Expressions (CTEs), Window Functions, and Temporary Tables. The Projects folder is intentionally outside the scope of these notes.

---

## Table of Contents

1. [How to Approach Advanced SQL](#1-how-to-approach-advanced-sql)
2. [Practice Database](#2-practice-database)
3. [Common Table Expressions (CTEs)](#3-common-table-expressions-ctes)
4. [Recursive CTEs](#4-recursive-ctes)
5. [Window Functions](#5-window-functions)
6. [Window Frames](#6-window-frames)
7. [Advanced Window-Function Patterns](#7-advanced-window-function-patterns)
8. [Temporary Tables](#8-temporary-tables)
9. [CTEs vs Subqueries vs Temporary Tables](#9-ctes-vs-subqueries-vs-temporary-tables)
10. [Performance and Query-Design Principles](#10-performance-and-query-design-principles)
11. [Common Mistakes and Debugging](#11-common-mistakes-and-debugging)
12. [Practice Exercises with Solutions](#12-practice-exercises-with-solutions)
13. [Quick Revision Reference](#13-quick-revision-reference)
14. [Completion Checklist](#14-completion-checklist)

---

# 1. How to Approach Advanced SQL

Basic querying retrieves and filters rows. Advanced SQL helps answer questions that involve multiple stages of logic, comparisons between rows, rankings, running totals, trends, and intermediate datasets.

The three topics in this folder solve different problems:

| Topic | Main purpose | Typical question |
|---|---|---|
| CTE | Give a query a readable, named intermediate result | Calculate monthly sales, then find the best month |
| Window function | Calculate across related rows without collapsing them | Rank employees while keeping each employee row |
| Temporary table | Store an intermediate result for later statements in a session | Build a cleaned dataset and analyse it in several steps |

These techniques are not mutually exclusive. A query can use CTEs and window functions together, and a temporary table can store the result of a query that uses both.

## 1.1 The key distinction: preserving rows vs grouping rows

`GROUP BY` combines rows into groups and returns one result row per group (unless additional grouping sets are used). A window function calculates across a set of related rows but normally preserves the individual rows.

For example, an aggregate query:

```sql
SELECT department_id, AVG(salary) AS department_avg
FROM employees
GROUP BY department_id;
```

returns one row per department.

A window query:

```sql
SELECT
    employee_id,
    department_id,
    salary,
    AVG(salary) OVER (PARTITION BY department_id) AS department_avg
FROM employees;
```

returns one row per employee and repeats the department average on each employee row.

## 1.2 Logical query-processing order

A useful simplified logical order for a `SELECT` query is:

1. `FROM` and `JOIN`
2. `WHERE`
3. `GROUP BY`
4. `HAVING`
5. Window-function calculations in the `SELECT` list (and, in PostgreSQL, `ORDER BY`)
6. `SELECT` output expressions
7. `DISTINCT`
8. `ORDER BY`
9. `LIMIT` / `OFFSET` / `FETCH`

This is a conceptual model, not a promise about the physical execution plan. The PostgreSQL planner may choose a different execution strategy while preserving the query's required result.

**Important consequence:** A window function cannot be used directly in `WHERE`, because `WHERE` is evaluated before window calculations. Use a CTE or subquery to calculate the window value first, then filter it in an outer query.

---

# 2. Practice Database

The examples use a small sales database. Run this setup in a practice database or a dedicated schema. If you already have tables with these names, use a separate schema or change the names before running the script.

```sql
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(60) NOT NULL
);

CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(80) NOT NULL,
    department_id INTEGER REFERENCES departments(department_id),
    manager_id INTEGER REFERENCES employees(employee_id),
    salary NUMERIC(10, 2) NOT NULL CHECK (salary >= 0),
    hire_date DATE NOT NULL
);

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60)
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_total NUMERIC(12, 2) NOT NULL CHECK (order_total >= 0)
);
```

Sample data:

```sql
INSERT INTO departments (department_id, department_name) VALUES
(1, 'Engineering'),
(2, 'Sales'),
(3, 'Finance'),
(4, 'Human Resources');

INSERT INTO employees
(employee_id, employee_name, department_id, manager_id, salary, hire_date)
VALUES
(101, 'Aarav', 1, NULL, 95000, '2020-02-10'),
(102, 'Diya', 1, 101, 78000, '2021-06-15'),
(103, 'Kabir', 1, 101, 78000, '2022-01-20'),
(104, 'Meera', 2, NULL, 88000, '2019-09-01'),
(105, 'Ishaan', 2, 104, 62000, '2021-03-12'),
(106, 'Anaya', 2, 104, 57000, '2023-07-05'),
(107, 'Rohan', 3, NULL, 82000, '2020-11-18'),
(108, 'Sara', 3, 107, 69000, '2022-04-25'),
(109, 'Vivaan', 4, NULL, 60000, '2021-08-09');

INSERT INTO customers (customer_id, customer_name, city) VALUES
(1, 'Aarav Traders', 'Ahmedabad'),
(2, 'Blue Sky Retail', 'Vadodara'),
(3, 'Cedar Stores', 'Surat'),
(4, 'Delta Mart', 'Ahmedabad'),
(5, 'Evergreen Shop', 'Rajkot');

INSERT INTO orders
(order_id, customer_id, order_date, order_status, order_total)
VALUES
(1001, 1, '2025-01-05', 'completed', 12000),
(1002, 2, '2025-01-11', 'completed', 8500),
(1003, 1, '2025-02-02', 'completed', 15000),
(1004, 3, '2025-02-14', 'cancelled', 7000),
(1005, 4, '2025-02-20', 'completed', 22000),
(1006, 2, '2025-03-03', 'completed', 11000),
(1007, 5, '2025-03-16', 'pending', 9500),
(1008, 3, '2025-03-22', 'completed', 18000),
(1009, 1, '2025-04-08', 'completed', 9000),
(1010, 4, '2025-04-19', 'completed', 25000),
(1011, 2, '2025-04-25', 'completed', 14000),
(1012, 5, '2025-05-02', 'completed', 16000);
```

The data is deliberately small so you can inspect results manually. Real datasets can contain thousands or millions of rows, so query design and execution plans matter.

---

# 3. Common Table Expressions (CTEs)

## 3.1 What is a CTE?

A **Common Table Expression (CTE)** is a named temporary result set defined at the beginning of a single SQL statement using the `WITH` clause. It can be referenced by the main query and, in some cases, by later CTEs in the same statement.

A CTE is useful for breaking a complicated query into understandable stages. It is similar in purpose to a derived table (a subquery in the `FROM` clause), but it gives the intermediate result a name.

General syntax:

```sql
WITH cte_name AS (
    SELECT ...
)
SELECT ...
FROM cte_name;
```

A CTE exists only for the statement in which it is defined. It is not a permanent database object and is not the same as a temporary table.

## 3.2 A simple CTE

Find completed orders above a chosen amount:

```sql
WITH large_orders AS (
    SELECT order_id, customer_id, order_date, order_total
    FROM orders
    WHERE order_status = 'completed'
      AND order_total > 10000
)
SELECT *
FROM large_orders
ORDER BY order_total DESC;
```

The query has two stages:

1. `large_orders` selects the relevant completed orders.
2. The main query reads and sorts that result.

The CTE name should describe what the result represents. Prefer names such as `monthly_sales`, `ranked_employees`, or `active_customers` over vague names such as `temp1` or `data`.

## 3.3 Why use a CTE?

CTEs can improve:

- **Readability:** Separate a large query into logical steps.
- **Maintainability:** Make individual stages easier to edit and test.
- **Reusability within a statement:** Refer to a named CTE more than once.
- **Recursive querying:** Traverse hierarchies and generate sequences.
- **Window-function filtering:** Calculate a rank in one stage and filter it in another.

A CTE does not automatically make a query faster. It is primarily a query-structuring feature; performance depends on the query, PostgreSQL version, planner decisions, and data distribution.

## 3.4 Multiple CTEs

You can define several CTEs separated by commas:

```sql
WITH completed_orders AS (
    SELECT order_id, customer_id, order_date, order_total
    FROM orders
    WHERE order_status = 'completed'
),
customer_totals AS (
    SELECT
        customer_id,
        COUNT(*) AS order_count,
        SUM(order_total) AS total_spent
    FROM completed_orders
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    ct.order_count,
    ct.total_spent
FROM customer_totals AS ct
JOIN customers AS c
    ON c.customer_id = ct.customer_id
ORDER BY ct.total_spent DESC;
```

The second CTE can use the first CTE because it appears later in the `WITH` list. A CTE generally cannot refer to a later sibling CTE unless recursion is being used through the supported recursive form.

## 3.5 CTE column names

You can define output column names after the CTE name:

```sql
WITH customer_summary (customer_id, number_of_orders, lifetime_value) AS (
    SELECT customer_id, COUNT(*), SUM(order_total)
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)
SELECT *
FROM customer_summary;
```

The number of declared names must match the number of columns returned by the CTE query. In most cases, using clear aliases inside the `SELECT` is easier to read.

## 3.6 CTEs with aggregation

Find monthly completed-order revenue:

```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        COUNT(*) AS order_count,
        SUM(order_total) AS revenue
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)::date
)
SELECT sales_month, order_count, revenue
FROM monthly_sales
ORDER BY sales_month;
```

`DATE_TRUNC('month', order_date)` returns a timestamp representing the beginning of the month. Casting it to `date` gives a date value for display and grouping.

## 3.7 CTEs with filtering in stages

Suppose you first calculate customer totals and then keep only customers whose total is above 20,000:

```sql
WITH customer_totals AS (
    SELECT customer_id, SUM(order_total) AS total_spent
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    ct.total_spent
FROM customer_totals AS ct
JOIN customers AS c USING (customer_id)
WHERE ct.total_spent > 20000
ORDER BY ct.total_spent DESC;
```

The CTE performs the aggregation; the outer query filters and presents the result.

## 3.8 CTEs and data modification

PostgreSQL supports data-modifying statements inside `WITH`. A CTE can use `INSERT`, `UPDATE`, or `DELETE` with `RETURNING`, and the returned rows can be used by the main statement.

Example: archive completed orders older than a chosen date into an archive table, then delete them from the source in one statement. First create the destination table with a compatible structure:

```sql
CREATE TABLE archived_orders AS
SELECT * FROM orders
WITH NO DATA;
```

Then:

```sql
WITH moved_orders AS (
    DELETE FROM orders
    WHERE order_status = 'completed'
      AND order_date < DATE '2025-02-01'
    RETURNING *
)
INSERT INTO archived_orders
SELECT *
FROM moved_orders;
```

The `DELETE ... RETURNING` CTE returns the deleted rows, which are inserted into the archive table. Run such examples only on practice data and inside a transaction when testing.

**Important:** Data-modifying CTEs execute as part of the same statement and transaction. Do not assume that sibling data-modifying CTEs execute in a simple textual order or can safely modify the same row more than once. Design them so their effects are unambiguous.

## 3.9 Materialization and PostgreSQL behaviour

A CTE is not necessarily a physically stored intermediate table. PostgreSQL can often inline a non-recursive CTE into the surrounding query, allowing the planner to optimise it together with the rest of the statement.

PostgreSQL supports:

```sql
WITH filtered_orders AS MATERIALIZED (
    SELECT *
    FROM orders
    WHERE order_status = 'completed'
)
SELECT *
FROM filtered_orders;
```

And:

```sql
WITH filtered_orders AS NOT MATERIALIZED (
    SELECT *
    FROM orders
    WHERE order_status = 'completed'
)
SELECT *
FROM filtered_orders;
```

- `MATERIALIZED` requests separate calculation of the CTE result.
- `NOT MATERIALIZED` requests that PostgreSQL fold the CTE into the parent query when permitted.
- These options are useful for specific optimisation situations, not decorations to add to every CTE.

PostgreSQL versions before 12 treated CTEs as optimisation fences in many cases. On modern PostgreSQL, the planner has more flexibility. Check the version and use `EXPLAIN` rather than relying on assumptions.

## 3.10 CTEs vs subqueries

Subquery form:

```sql
SELECT customer_id, total_spent
FROM (
    SELECT customer_id, SUM(order_total) AS total_spent
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
) AS customer_totals
WHERE total_spent > 20000;
```

CTE form:

```sql
WITH customer_totals AS (
    SELECT customer_id, SUM(order_total) AS total_spent
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)
SELECT customer_id, total_spent
FROM customer_totals
WHERE total_spent > 20000;
```

Both can express the same logic. Choose the form that makes the query easiest to understand. A CTE is especially helpful when there are multiple logical stages or when the intermediate result is referenced more than once.

---

# 4. Recursive CTEs

## 4.1 What is a recursive CTE?

A **recursive CTE** is a CTE that refers to its own name. It is useful when data has a hierarchical or repeated relationship, such as:

- Employee-manager reporting structures.
- Category trees.
- Folder and directory hierarchies.
- Bill of materials.
- Parent-child records.
- Generating a sequence of dates or numbers.

General structure:

```sql
WITH RECURSIVE cte_name AS (
    -- Anchor member: starting rows
    SELECT ...

    UNION ALL

    -- Recursive member: produces the next level
    SELECT ...
    FROM source_table
    JOIN cte_name ON ...
)
SELECT *
FROM cte_name;
```

A recursive CTE has two essential parts:

1. **Anchor member:** Produces the initial row or rows. It does not reference the recursive CTE.
2. **Recursive member:** Uses rows produced by the previous iteration to find or calculate the next rows.

The recursive process continues until the recursive member returns no new rows (or until an explicit limit/condition stops it).

## 4.2 Generate a number sequence

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    WHERE n < 10
)
SELECT n
FROM numbers;
```

Conceptually:

- Anchor produces `1`.
- First recursive step produces `2`.
- Next step produces `3`.
- This continues until `10` is produced.
- The condition `n < 10` prevents another row from being generated.

PostgreSQL also has `generate_series()` for many sequence-generation tasks:

```sql
SELECT generate_series(1, 10) AS n;
```

Use a recursive CTE when you need recursive logic, not merely because you need a list of numbers.

## 4.3 Employee hierarchy

Use the `employees` table's `manager_id` relationship. Begin with employees who have no manager, then find their direct reports:

```sql
WITH RECURSIVE employee_hierarchy AS (
    SELECT
        employee_id,
        employee_name,
        manager_id,
        1 AS hierarchy_level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.employee_id,
        e.employee_name,
        e.manager_id,
        eh.hierarchy_level + 1
    FROM employees AS e
    JOIN employee_hierarchy AS eh
        ON e.manager_id = eh.employee_id
)
SELECT
    employee_id,
    employee_name,
    manager_id,
    hierarchy_level
FROM employee_hierarchy
ORDER BY hierarchy_level, employee_id;
```

The anchor selects top-level employees. The recursive member joins employees to the managers already found and increments the hierarchy level.

## 4.4 Track the path

Sometimes you need to know the route through the hierarchy, not just the current level. An array can store the path:

```sql
WITH RECURSIVE employee_hierarchy AS (
    SELECT
        employee_id,
        employee_name,
        manager_id,
        ARRAY[employee_id] AS path,
        1 AS hierarchy_level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.employee_id,
        e.employee_name,
        e.manager_id,
        eh.path || e.employee_id,
        eh.hierarchy_level + 1
    FROM employees AS e
    JOIN employee_hierarchy AS eh
        ON e.manager_id = eh.employee_id
    WHERE NOT e.employee_id = ANY(eh.path)
)
SELECT *
FROM employee_hierarchy
ORDER BY path;
```

The condition prevents revisiting an employee already present in the current path. This is a basic cycle-protection technique.

## 4.5 UNION ALL vs UNION in recursion

- `UNION ALL` keeps every generated row and is generally more efficient when duplicates are not a problem.
- `UNION` removes duplicate complete rows between recursive results, which can sometimes prevent repeated output but adds duplicate-elimination work.

Do not rely on `UNION` alone as a universal cycle-prevention strategy. If the recursive output includes changing values such as a level or path, the same node can still appear in different rows. Explicitly design cycle detection where cycles are possible.

## 4.6 Recursive CTE safety

A recursive query can generate a very large number of rows or fail to terminate if its recursive condition is incorrect.

Good practices:

- Make the anchor set intentional.
- Ensure each recursive step moves toward a stopping condition.
- Add explicit depth limits where appropriate.
- Detect cycles in graph-like data.
- Test on a small hierarchy first.
- Inspect row counts before running against large production data.

Example depth guard:

```sql
WITH RECURSIVE hierarchy AS (
    SELECT employee_id, manager_id, 1 AS level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.employee_id, e.manager_id, h.level + 1
    FROM employees AS e
    JOIN hierarchy AS h ON e.manager_id = h.employee_id
    WHERE h.level < 20
)
SELECT * FROM hierarchy;
```

A depth limit is a safeguard, not a substitute for correct recursive logic.

---

# 5. Window Functions

## 5.1 What is a window function?

A **window function** performs a calculation across a set of rows related to the current row. Unlike ordinary aggregate queries with `GROUP BY`, a window function normally preserves each row in the output.

General syntax:

```sql
function_name(expression) OVER (
    [PARTITION BY partition_expression]
    [ORDER BY sort_expression]
    [frame_clause]
)
```

The `OVER` clause defines the **window**: the set of rows considered for the calculation of the current row.

Main parts:

| Clause | Meaning |
|---|---|
| `OVER` | Marks the expression as a window function call |
| `PARTITION BY` | Divides rows into independent groups/windows |
| `ORDER BY` | Defines order within each window |
| Frame clause | Restricts which rows in the ordered partition are included for the current row |

## 5.2 Aggregate functions as window functions

Many aggregate functions can be used with `OVER`:

```sql
SELECT
    employee_name,
    department_id,
    salary,
    AVG(salary) OVER (PARTITION BY department_id) AS department_average,
    MAX(salary) OVER (PARTITION BY department_id) AS department_maximum
FROM employees
ORDER BY department_id, employee_id;
```

Each employee remains in the result. The department average and maximum are calculated over the employee's department.

## 5.3 PARTITION BY

`PARTITION BY` divides the result into independent windows. It is similar to grouping conceptually, but it does not collapse each partition into a single row.

```sql
SELECT
    employee_name,
    department_id,
    salary,
    SUM(salary) OVER (PARTITION BY department_id) AS department_payroll
FROM employees;
```

Without `PARTITION BY`, the window normally covers all rows in the query result:

```sql
SELECT
    employee_name,
    salary,
    AVG(salary) OVER () AS company_average_salary
FROM employees;
```

## 5.4 ORDER BY inside OVER

The `ORDER BY` inside `OVER` controls the order used by the window calculation. It does **not** guarantee the final display order of the query. Use an outer `ORDER BY` when you need predictable presentation.

```sql
SELECT
    employee_name,
    hire_date,
    ROW_NUMBER() OVER (ORDER BY hire_date, employee_id) AS hire_sequence
FROM employees
ORDER BY hire_date, employee_id;
```

The `employee_id` tie-breaker makes the ordering deterministic when two employees share a hire date.

## 5.5 Ranking functions

### ROW_NUMBER()

Assigns a unique sequential number to each row in a window, starting at 1. Ties are still assigned different row numbers.

```sql
SELECT
    employee_name,
    department_id,
    salary,
    ROW_NUMBER() OVER (
        PARTITION BY department_id
        ORDER BY salary DESC, employee_id
    ) AS row_num
FROM employees;
```

Use `ROW_NUMBER()` when you need exactly one first row, second row, and so on. Add a tie-breaker if the result must be deterministic.

### RANK()

Rows with equal ordering values receive the same rank. The next rank is skipped after a tie.

For values `100, 100, 90`, ranks are `1, 1, 3`.

```sql
SELECT
    employee_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;
```

### DENSE_RANK()

Rows with equal ordering values receive the same rank, but the next rank is not skipped.

For values `100, 100, 90`, dense ranks are `1, 1, 2`.

```sql
SELECT
    employee_name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_salary_rank
FROM employees;
```

### Ranking comparison

| Function | Ties | Example values `100, 100, 90` |
|---|---|---|
| `ROW_NUMBER()` | Different number for every row | 1, 2, 3 (tie order may vary without a tie-breaker) |
| `RANK()` | Same rank; gaps after ties | 1, 1, 3 |
| `DENSE_RANK()` | Same rank; no gaps | 1, 1, 2 |

## 5.6 Find the top employees in each department

A window function cannot be placed directly in `WHERE`. Calculate the rank in a CTE, then filter it:

```sql
WITH ranked_employees AS (
    SELECT
        employee_id,
        employee_name,
        department_id,
        salary,
        RANK() OVER (
            PARTITION BY department_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT
    employee_name,
    department_id,
    salary,
    salary_rank
FROM ranked_employees
WHERE salary_rank <= 2
ORDER BY department_id, salary_rank, employee_name;
```

This returns the top two salary ranks per department, including ties. If you need exactly two employees per department, use `ROW_NUMBER()` with a deterministic tie-breaker instead.

## 5.7 LAG() and LEAD()

`LAG()` accesses a value from a preceding row in the window order. `LEAD()` accesses a value from a following row.

Syntax:

```sql
LAG(expression [, offset [, default_value]]) OVER (...)
LEAD(expression [, offset [, default_value]]) OVER (...)
```

Example: compare each order with the previous order for the same customer:

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    order_total,
    LAG(order_total) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS previous_order_total,
    order_total - LAG(order_total) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS change_from_previous
FROM orders
WHERE order_status = 'completed'
ORDER BY customer_id, order_date, order_id;
```

The first row in each partition has no preceding row, so `LAG()` returns `NULL` unless a default is supplied.

Example with a default:

```sql
LAG(order_total, 1, 0) OVER (
    PARTITION BY customer_id
    ORDER BY order_date, order_id
)
```

`LEAD()` is useful for comparing a row with the next event, next transaction, or next measurement.

## 5.8 FIRST_VALUE(), LAST_VALUE(), and NTH_VALUE()

These functions return a value from a position within the current window frame:

```sql
FIRST_VALUE(expression) OVER (...)
LAST_VALUE(expression) OVER (...)
NTH_VALUE(expression, n) OVER (...)
```

Example: show the highest salary in each department beside every employee:

```sql
SELECT
    employee_name,
    department_id,
    salary,
    FIRST_VALUE(employee_name) OVER (
        PARTITION BY department_id
        ORDER BY salary DESC, employee_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS highest_paid_employee
FROM employees
ORDER BY department_id, salary DESC;
```

`LAST_VALUE()` often surprises beginners because its result depends on the frame. With an ordered window's default frame, it may return the last value only up to the current row or peer group, not the final row of the entire partition.

To get the last value across the whole partition, specify the full frame:

```sql
LAST_VALUE(salary) OVER (
    PARTITION BY department_id
    ORDER BY salary, employee_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
)
```

## 5.9 NTILE()

`NTILE(n)` distributes ordered rows into `n` buckets that are as equal in size as possible.

```sql
SELECT
    employee_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS salary_quartile_group
FROM employees;
```

This creates four approximately equal-sized groups. It is useful for rough segmentation, but it is not the same as calculating statistical quartile boundaries with a percentile function.

## 5.10 PERCENT_RANK() and CUME_DIST()

- `PERCENT_RANK()` calculates relative rank: `(rank - 1) / (partition row count - 1)`. For a single-row partition, PostgreSQL returns 0.
- `CUME_DIST()` calculates the proportion of rows that are less than or equal to the current row according to the window ordering (including peers).

```sql
SELECT
    employee_name,
    salary,
    PERCENT_RANK() OVER (ORDER BY salary) AS percent_rank,
    CUME_DIST() OVER (ORDER BY salary) AS cumulative_distribution
FROM employees
ORDER BY salary;
```

The direction of the window `ORDER BY` matters. With ascending salary, the lowest salaries appear first; with descending salary, the interpretation reverses.

## 5.11 Aggregate window calculations

Running total:

```sql
SELECT
    order_date,
    order_id,
    order_total,
    SUM(order_total) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

Running average:

```sql
SELECT
    order_date,
    order_total,
    AVG(order_total) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_average
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

Partitioned running total, restarting for each customer:

```sql
SELECT
    customer_id,
    order_date,
    order_total,
    SUM(order_total) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS customer_running_total
FROM orders
WHERE order_status = 'completed'
ORDER BY customer_id, order_date, order_id;
```

## 5.12 Named windows

PostgreSQL allows a window definition to be named with the `WINDOW` clause. This avoids repeating the same `PARTITION BY` and `ORDER BY` expressions:

```sql
SELECT
    employee_name,
    department_id,
    salary,
    RANK() OVER department_salary AS salary_rank,
    AVG(salary) OVER department_salary AS department_average
FROM employees
WINDOW department_salary AS (
    PARTITION BY department_id
    ORDER BY salary DESC
)
ORDER BY department_id, salary DESC;
```

Use named windows when several calculations share the same window definition. Do not introduce them when they make a small query harder to read.

---

# 6. Window Frames

## 6.1 What is a window frame?

A **window frame** is the subset of rows within a window partition that is considered for the current row. It is especially important for aggregate window functions and value functions such as `FIRST_VALUE()` and `LAST_VALUE()`.

Common frame boundaries:

- `UNBOUNDED PRECEDING`: from the first row of the partition.
- `n PRECEDING`: a specified number of rows or range units before the current row.
- `CURRENT ROW`: the current row (and, for `RANGE`/`GROUPS` frames, potentially its peers).
- `n FOLLOWING`: a specified number of rows or range units after the current row.
- `UNBOUNDED FOLLOWING`: through the last row of the partition.

## 6.2 ROWS frame

`ROWS` counts physical rows in the ordered partition.

```sql
SUM(order_total) OVER (
    ORDER BY order_date, order_id
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
)
```

For each current row, this sums that row and up to the two immediately preceding rows in the specified order.

## 6.3 RANGE frame

`RANGE` defines a frame based on the ordering value and its peers. With an offset, it works with a value range rather than a fixed number of physical rows. PostgreSQL imposes data-type and ordering requirements for offset `RANGE` frames.

A common default-frame surprise is that when an ordered window uses the default frame, it is generally equivalent to a range from the partition start through the current row's last peer. Rows with the same ordering value can therefore share the same running aggregate result.

To get a row-by-row running total, use a unique ordering and an explicit `ROWS` frame.

## 6.4 GROUPS frame

`GROUPS` counts peer groups rather than individual rows. A peer group contains rows equal on all window `ORDER BY` expressions.

This is useful when the logic should include a certain number of distinct ordering-value groups around the current group.

## 6.5 Exclusion options

PostgreSQL supports frame exclusion options such as:

- `EXCLUDE CURRENT ROW`
- `EXCLUDE GROUP`
- `EXCLUDE TIES`
- `EXCLUDE NO OTHERS`

These remove selected rows from the frame after its boundaries are determined. They are advanced options; understand the basic frame first and consult PostgreSQL documentation for exact behaviour in a complex frame.

## 6.6 Moving average example

Calculate a three-row moving average of completed orders:

```sql
SELECT
    order_date,
    order_id,
    order_total,
    ROUND(
        AVG(order_total) OVER (
            ORDER BY order_date, order_id
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_average_3_orders
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

For the first row, the frame contains one row; for the second, two rows; from the third onward, it contains up to three rows.

## 6.7 Full-partition frame

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
```

This includes every row in the partition for every current row. It is often useful with `LAST_VALUE()` or when a whole-partition aggregate is required alongside each detail row.

---

# 7. Advanced Window-Function Patterns

## 7.1 Top N per group

Use `ROW_NUMBER()` for exactly N rows per group, or `RANK()` / `DENSE_RANK()` when ties should be retained.

Exactly one highest-paid employee per department:

```sql
WITH ranked AS (
    SELECT
        employee_id,
        employee_name,
        department_id,
        salary,
        ROW_NUMBER() OVER (
            PARTITION BY department_id
            ORDER BY salary DESC, employee_id
        ) AS rn
    FROM employees
)
SELECT employee_id, employee_name, department_id, salary
FROM ranked
WHERE rn = 1
ORDER BY department_id;
```

All employees tied for the highest salary in their department:

```sql
WITH ranked AS (
    SELECT
        employee_id,
        employee_name,
        department_id,
        salary,
        RANK() OVER (
            PARTITION BY department_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT *
FROM ranked
WHERE salary_rank = 1
ORDER BY department_id, employee_id;
```

## 7.2 Compare current and previous period

First aggregate sales by month, then use `LAG()` to compare months:

```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(order_total) AS revenue
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)::date
),
monthly_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    revenue,
    previous_month_revenue,
    revenue - previous_month_revenue AS revenue_change,
    ROUND(
        100.0 * (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS percentage_change
FROM monthly_comparison
ORDER BY sales_month;
```

`NULLIF(previous_month_revenue, 0)` prevents division by zero. The first month has no previous month, so its comparison is `NULL`.

## 7.3 Running percentage of total

```sql
SELECT
    order_id,
    order_total,
    SUM(order_total) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue,
    SUM(order_total) OVER () AS all_order_revenue,
    ROUND(
        100.0 * SUM(order_total) OVER (
            ORDER BY order_date, order_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) / NULLIF(SUM(order_total) OVER (), 0),
        2
    ) AS running_percentage_of_total
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

This calculates the cumulative contribution of each order to the total completed-order revenue in the filtered result.

## 7.4 Deduplicate while keeping the latest row

A common pattern is to retain the latest record for each business key:

```sql
WITH numbered AS (
    SELECT
        o.*,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC, order_id DESC
        ) AS rn
    FROM orders AS o
)
SELECT *
FROM numbered
WHERE rn = 1;
```

This returns the latest order per customer. The ordering includes `order_id` as a tie-breaker in case multiple orders have the same date.

To delete duplicates, do not copy this query directly into a production `DELETE`. First identify a stable unique key, inspect the rows that would be removed, back up the data, and use a transaction.

## 7.5 Identify gaps between events

`LAG()` can compare consecutive dates:

```sql
WITH ordered_orders AS (
    SELECT
        customer_id,
        order_date,
        order_id,
        LAG(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS previous_order_date
    FROM orders
)
SELECT
    customer_id,
    order_date,
    previous_order_date,
    order_date - previous_order_date AS days_since_previous_order
FROM ordered_orders
WHERE previous_order_date IS NOT NULL
ORDER BY customer_id, order_date;
```

Subtracting one `date` from another in PostgreSQL returns an integer number of days.

## 7.6 Conditional aggregation with windows

```sql
SELECT
    customer_id,
    order_id,
    order_status,
    order_total,
    COUNT(*) FILTER (WHERE order_status = 'completed') OVER (
        PARTITION BY customer_id
    ) AS completed_order_count,
    SUM(order_total) FILTER (WHERE order_status = 'completed') OVER (
        PARTITION BY customer_id
    ) AS completed_order_value
FROM orders
ORDER BY customer_id, order_date;
```

The `FILTER` clause limits the rows used by that aggregate calculation. It does not remove other rows from the query output.

## 7.7 PostgreSQL DISTINCT ON as an alternative

PostgreSQL provides `DISTINCT ON`, which can select the first row in each group according to an ordering:

```sql
SELECT DISTINCT ON (customer_id)
    customer_id,
    order_id,
    order_date,
    order_total
FROM orders
ORDER BY customer_id, order_date DESC, order_id DESC;
```

This is a PostgreSQL-specific alternative for some “latest row per group” problems. The `DISTINCT ON` expressions must match the leftmost `ORDER BY` expressions. Use window functions when portability or more complex ranking logic is important.

---

# 8. Temporary Tables

## 8.1 What is a temporary table?

A **temporary table** is a table created for temporary use, generally within a database session or transaction. It can hold intermediate data across multiple SQL statements without becoming a permanent application table.

Temporary tables are useful when:

- An intermediate result is needed by several separate statements.
- A multi-step analysis is easier to perform in stages.
- A complex result should be inspected before the next step.
- You need to transform or index a working dataset during a session.

Unlike a CTE, a temporary table can be referenced by later statements while it exists.

## 8.2 Create a temporary table

```sql
CREATE TEMP TABLE completed_orders AS
SELECT *
FROM orders
WHERE order_status = 'completed';
```

`TEMP` and `TEMPORARY` are equivalent in this context:

```sql
CREATE TEMPORARY TABLE customer_totals (
    customer_id INTEGER,
    total_spent NUMERIC(12, 2)
);
```

You can also create the table with `CREATE TEMP TABLE ... AS SELECT ...` to infer the output column types from the query.

## 8.3 Insert into a temporary table

```sql
INSERT INTO customer_totals (customer_id, total_spent)
SELECT
    customer_id,
    SUM(order_total)
FROM orders
WHERE order_status = 'completed'
GROUP BY customer_id;
```

Then query it:

```sql
SELECT *
FROM customer_totals
ORDER BY total_spent DESC;
```

## 8.4 Use a temporary table across multiple steps

```sql
CREATE TEMP TABLE monthly_revenue AS
SELECT
    DATE_TRUNC('month', order_date)::date AS sales_month,
    SUM(order_total) AS revenue
FROM orders
WHERE order_status = 'completed'
GROUP BY DATE_TRUNC('month', order_date)::date;

SELECT *
FROM monthly_revenue
ORDER BY sales_month;

SELECT
    sales_month,
    revenue,
    revenue - LAG(revenue) OVER (ORDER BY sales_month) AS change_from_previous_month
FROM monthly_revenue
ORDER BY sales_month;
```

The first statement creates and fills the temporary table. The following statements reuse it.

## 8.5 Temporary-table lifetime: ON COMMIT

PostgreSQL supports three important options:

```sql
CREATE TEMP TABLE session_work (...) ON COMMIT PRESERVE ROWS;
```

- `ON COMMIT PRESERVE ROWS` is the default. The rows remain after a transaction commits, until the session ends or the table is dropped.
- `ON COMMIT DELETE ROWS` keeps the table but removes its rows at transaction commit.
- `ON COMMIT DROP` drops the temporary table at transaction commit.

Examples:

```sql
CREATE TEMP TABLE work_delete_rows (
    id INTEGER,
    description TEXT
) ON COMMIT DELETE ROWS;
```

```sql
CREATE TEMP TABLE work_drop (
    id INTEGER,
    description TEXT
) ON COMMIT DROP;
```

The `ON COMMIT` behaviour is easiest to test inside an explicit transaction:

```sql
BEGIN;

CREATE TEMP TABLE transaction_work (
    id INTEGER
) ON COMMIT DROP;

INSERT INTO transaction_work VALUES (1), (2);
SELECT * FROM transaction_work;

COMMIT;

-- The table has been dropped after COMMIT.
```

## 8.6 Temporary tables and sessions

Temporary tables are session-local. Different database sessions can create temporary tables with the same name without sharing their data.

A temporary table is not a way to share data between different users or independent sessions. If an application connection pool uses different sessions, do not assume a temporary table created on one connection will exist on another connection.

## 8.7 Temporary schemas and name resolution

PostgreSQL creates a temporary schema for the session. Temporary tables are placed in that schema, which is searched before ordinary schemas for unqualified relation names in normal name resolution.

This means a temporary table can shadow a permanent table with the same unqualified name in that session. Avoid confusing name collisions; use clear temporary-table names and schema qualification when needed.

## 8.8 Index a temporary table

Temporary tables can have indexes:

```sql
CREATE INDEX idx_completed_orders_customer
ON completed_orders (customer_id);
```

An index may help when a temporary table is large and repeatedly filtered or joined. For a tiny table used once, index creation may cost more than it saves.

After making substantial changes to a temporary table, PostgreSQL may benefit from updated statistics:

```sql
ANALYZE completed_orders;
```

## 8.9 Modify and inspect temporary tables

Temporary tables support ordinary table operations:

```sql
UPDATE customer_totals
SET total_spent = total_spent * 1.05
WHERE total_spent > 20000;

ALTER TABLE customer_totals
ADD COLUMN customer_segment VARCHAR(20);

SELECT *
FROM customer_totals;
```

Use `DROP TABLE` when you want to remove a temporary table before the session ends:

```sql
DROP TABLE IF EXISTS completed_orders;
```

The `IF EXISTS` clause avoids an error if the table is absent.

## 8.10 Temporary table vs permanent table

| Feature | Temporary table | Permanent table |
|---|---|---|
| Lifetime | Session/transaction rules | Until explicitly dropped |
| Visibility | Session-local | Available to authorised sessions |
| Typical use | Intermediate work and analysis | Application/business data |
| Indexes | Supported | Supported |
| Constraints | Supported | Supported |
| Persistence after session ends | No | Yes |

## 8.11 Temporary table vs CTE

Use a CTE when the intermediate result is needed only within one statement. Use a temporary table when it must survive across multiple statements in the same session or needs to be inspected, indexed, or modified between steps.

---

# 9. CTEs vs Subqueries vs Temporary Tables

These tools can all represent intermediate data, but their scope and use differ.

| Feature | Subquery | CTE | Temporary table |
|---|---|---|---|
| Definition | Nested query | Named query in `WITH` | `CREATE TEMP TABLE` statement |
| Scope | Part of containing statement | One SQL statement | Session or transaction, depending on options |
| Reuse | Usually limited to its location | Can be referenced within the statement | Across multiple statements in the session |
| Stored as a table object | No | No permanent table object | Yes, temporary relation |
| Can be indexed separately | No | Not directly as a separate table | Yes |
| Best for | Small, local nested logic | Readable multi-stage statements | Multi-statement workflows |

### Decision guide

- Use a **subquery** when a small nested expression is clear and used once.
- Use a **CTE** when the query has meaningful stages or a calculated result needs a name.
- Use a **recursive CTE** for hierarchical or iterative relationships.
- Use a **window function** when you need row-level output plus rankings, comparisons, or calculations across related rows.
- Use a **temporary table** when the intermediate result must be reused or changed across several statements in the same session.

Do not choose a technique merely because it looks more advanced. Choose the simplest form that expresses the required logic clearly and performs adequately.

---

# 10. Performance and Query-Design Principles

## 10.1 Measure before optimising

Use PostgreSQL's query-plan tools:

```sql
EXPLAIN
SELECT customer_id, SUM(order_total)
FROM orders
WHERE order_status = 'completed'
GROUP BY customer_id;
```

`EXPLAIN` displays the planned operations without executing the query.

```sql
EXPLAIN ANALYZE
SELECT customer_id, SUM(order_total)
FROM orders
WHERE order_status = 'completed'
GROUP BY customer_id;
```

`EXPLAIN ANALYZE` executes the statement and reports actual runtime information. For a `SELECT`, this is generally safe from data modification. For data-modifying statements, it actually performs the modification; use a transaction and roll it back when appropriate.

## 10.2 Indexes and window queries

An index that matches a common filter or ordering pattern may help, but an index does not guarantee that a window query avoids sorting. For example:

```sql
CREATE INDEX idx_orders_customer_date
ON orders (customer_id, order_date, order_id);
```

This index may help queries that filter or order by customer and date. Whether it is used depends on table size, selectivity, query shape, and planner estimates.

## 10.3 Filter early when logically correct

Reducing the input rows before expensive calculations can help. However, moving a filter before a window function can change the meaning of the result.

For example, filtering to completed orders before calculating a customer's running total means the running total includes only completed orders. Calculating over all orders and filtering afterwards means the window may include pending and cancelled rows. Decide which meaning the business question requires.

## 10.4 Avoid unnecessary SELECT *

Select only the columns needed. This improves readability and can reduce data transfer and memory use, especially for wide tables.

## 10.5 Use deterministic ordering

When using `ROW_NUMBER()`, `LAG()`, `LEAD()`, or running calculations, add enough ordering columns to make the order deterministic when ties matter.

Weak:

```sql
ROW_NUMBER() OVER (ORDER BY order_date)
```

More deterministic:

```sql
ROW_NUMBER() OVER (ORDER BY order_date, order_id)
```

## 10.6 Be aware of row growth in joins

A join can multiply rows when either side contains multiple matches. If a window function is applied after such a join, the ranking or sum may be calculated over duplicated rows. Check join cardinality before applying window calculations.

## 10.7 Temporary-table costs

Temporary tables can make multi-step workflows easier, but they still use database resources. Creating, writing, indexing, and analysing them have costs. Avoid creating many temporary tables for steps that could be handled simply in one query.

## 10.8 Keep transactions and data changes controlled

When experimenting with data-modifying CTEs or temporary-table workflows, use transactions where appropriate:

```sql
BEGIN;

-- Test data-changing statements here.

ROLLBACK; -- Discard the test changes.
```

Remember that a temporary table created with `ON COMMIT DROP` will disappear when the transaction commits, while the default temporary table normally survives commit until the session ends.

---

# 11. Common Mistakes and Debugging

| Mistake | Why it happens | Correct approach |
|---|---|---|
| Using a window function in `WHERE` | Window values are calculated after `WHERE` | Calculate in a CTE/subquery, filter outside |
| Assuming a CTE is a stored table | A CTE is scoped to one statement | Use a temporary or permanent table if later statements need it |
| Assuming CTEs are always faster | CTEs are a structuring feature, not a speed guarantee | Inspect the plan with `EXPLAIN` |
| Forgetting `PARTITION BY` | The calculation unintentionally covers all rows | Partition by the required business group |
| Confusing `RANK` and `DENSE_RANK` | Both give equal values equal ranks | Remember that `RANK` leaves gaps; `DENSE_RANK` does not |
| Using `ROW_NUMBER` without a tie-breaker | Equal sort values can be ordered unpredictably | Add a unique or stable secondary sort column |
| Misunderstanding `LAST_VALUE` | The default frame may end at the current peer group | Specify `UNBOUNDED FOLLOWING` for the whole partition |
| Assuming window `ORDER BY` sorts final output | Window ordering and result ordering are separate | Add an outer `ORDER BY` |
| Recursive CTE never stops | Recursive member keeps generating rows | Add a correct stopping condition and cycle protection |
| Using `UNION` as the only cycle safeguard | Changing columns can make repeated nodes distinct | Track visited identifiers/path explicitly |
| Temporary table missing in another connection | Temporary tables are session-local | Use the same session or a permanent/shared table |
| Temporary table disappears after commit | `ON COMMIT DROP` or `DELETE ROWS` was specified | Check its `ON COMMIT` option |
| Temporary table name hides a permanent table | Temporary schema has name-resolution priority | Avoid collisions or qualify the permanent table's schema |
| Ranking after a multiplying join | Join creates duplicate rows | Verify join cardinality and aggregate/deduplicate at the right stage |

## 11.1 A practical debugging sequence

1. Run the anchor or first CTE by itself.
2. Check its row count and sample rows.
3. Add the next CTE and verify its output.
4. For a window function, inspect the partition and ordering columns.
5. Check how ties and `NULL` values are handled.
6. Add the outer filter only after verifying the calculated values.
7. Use `EXPLAIN` or `EXPLAIN ANALYZE` when performance is the concern.

---

# 12. Practice Exercises with Solutions

Use the practice database from Section 2. Try each exercise before reading its solution. These exercises progress from basic understanding to multi-stage analytical queries.

## Exercise 1 — CTE for completed orders

**Task:** Use a CTE to return all completed orders above 12,000.

```sql
WITH qualifying_orders AS (
    SELECT order_id, customer_id, order_date, order_total
    FROM orders
    WHERE order_status = 'completed'
      AND order_total > 12000
)
SELECT *
FROM qualifying_orders
ORDER BY order_total DESC;
```

## Exercise 2 — Multiple CTEs

**Task:** Calculate completed-order totals per customer and display the customer name and total spent.

```sql
WITH completed_orders AS (
    SELECT customer_id, order_total
    FROM orders
    WHERE order_status = 'completed'
),
customer_totals AS (
    SELECT customer_id, SUM(order_total) AS total_spent
    FROM completed_orders
    GROUP BY customer_id
)
SELECT c.customer_name, ct.total_spent
FROM customer_totals AS ct
JOIN customers AS c USING (customer_id)
ORDER BY ct.total_spent DESC;
```

## Exercise 3 — Monthly sales CTE

**Task:** Calculate completed revenue by month.

```sql
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month,
           SUM(order_total) AS revenue
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)::date
)
SELECT *
FROM monthly_sales
ORDER BY month;
```

## Exercise 4 — Recursive number sequence

**Task:** Generate integers from 1 to 15 using a recursive CTE.

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 15
)
SELECT n FROM numbers;
```

## Exercise 5 — Employee hierarchy

**Task:** Display employees starting from top-level managers and include their hierarchy level.

```sql
WITH RECURSIVE hierarchy AS (
    SELECT employee_id, employee_name, manager_id, 1 AS level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.employee_id, e.employee_name, e.manager_id, h.level + 1
    FROM employees AS e
    JOIN hierarchy AS h ON e.manager_id = h.employee_id
)
SELECT *
FROM hierarchy
ORDER BY level, employee_id;
```

## Exercise 6 — ROW_NUMBER

**Task:** Number employees by salary from highest to lowest, separately in each department.

```sql
SELECT
    employee_name,
    department_id,
    salary,
    ROW_NUMBER() OVER (
        PARTITION BY department_id
        ORDER BY salary DESC, employee_id
    ) AS row_number_in_department
FROM employees;
```

## Exercise 7 — RANK and DENSE_RANK

**Task:** Show both rank types for employees ordered by salary.

```sql
SELECT
    employee_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_dense_rank
FROM employees
ORDER BY salary DESC, employee_id;
```

## Exercise 8 — Top two employees per department

**Task:** Return the top two salary positions per department, including ties.

```sql
WITH ranked AS (
    SELECT *,
           RANK() OVER (
               PARTITION BY department_id
               ORDER BY salary DESC
           ) AS rnk
    FROM employees
)
SELECT employee_name, department_id, salary, rnk
FROM ranked
WHERE rnk <= 2
ORDER BY department_id, rnk, employee_name;
```

## Exercise 9 — Department average beside every employee

**Task:** Display each employee and their department's average salary.

```sql
SELECT
    employee_name,
    department_id,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department_id), 2) AS department_average
FROM employees
ORDER BY department_id, employee_id;
```

## Exercise 10 — Company average

**Task:** Show each employee's salary and the overall average salary.

```sql
SELECT
    employee_name,
    salary,
    ROUND(AVG(salary) OVER (), 2) AS company_average
FROM employees;
```

## Exercise 11 — Previous order amount

**Task:** Show each completed order and the previous completed order amount for that customer.

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    order_total,
    LAG(order_total) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS previous_order_total
FROM orders
WHERE order_status = 'completed'
ORDER BY customer_id, order_date, order_id;
```

## Exercise 12 — Next order date

**Task:** Show the next order date for each customer.

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    LEAD(order_date) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS next_order_date
FROM orders
ORDER BY customer_id, order_date, order_id;
```

## Exercise 13 — Running total

**Task:** Calculate cumulative completed-order revenue over time.

```sql
SELECT
    order_date,
    order_id,
    order_total,
    SUM(order_total) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

## Exercise 14 — Customer running total

**Task:** Calculate a running total that restarts for each customer.

```sql
SELECT
    customer_id,
    order_date,
    order_total,
    SUM(order_total) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS customer_running_total
FROM orders
WHERE order_status = 'completed'
ORDER BY customer_id, order_date, order_id;
```

## Exercise 15 — Three-row moving average

**Task:** Calculate the average order amount across the current and two preceding completed orders.

```sql
SELECT
    order_date,
    order_id,
    order_total,
    ROUND(AVG(order_total) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_average
FROM orders
WHERE order_status = 'completed'
ORDER BY order_date, order_id;
```

## Exercise 16 — Latest order per customer

**Task:** Return the latest order for every customer using a window function.

```sql
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY order_date DESC, order_id DESC
           ) AS rn
    FROM orders
)
SELECT order_id, customer_id, order_date, order_total
FROM ranked
WHERE rn = 1
ORDER BY customer_id;
```

## Exercise 17 — Month-over-month change

**Task:** Calculate monthly revenue and its difference from the previous month.

```sql
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month,
           SUM(order_total) AS revenue
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)::date
),
comparison AS (
    SELECT month,
           revenue,
           LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly
)
SELECT month,
       revenue,
       previous_revenue,
       revenue - previous_revenue AS revenue_change
FROM comparison
ORDER BY month;
```

## Exercise 18 — Salary quartile groups

**Task:** Divide employees into four salary groups.

```sql
SELECT
    employee_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC, employee_id) AS salary_group
FROM employees
ORDER BY salary DESC, employee_id;
```

## Exercise 19 — Create a temporary table

**Task:** Create a temporary table containing completed orders and query it.

```sql
CREATE TEMP TABLE completed_orders_work AS
SELECT *
FROM orders
WHERE order_status = 'completed';

SELECT *
FROM completed_orders_work
ORDER BY order_date;
```

## Exercise 20 — Temporary table with customer totals

**Task:** Store completed-order totals per customer in a temporary table, then display customers spending more than 20,000.

```sql
CREATE TEMP TABLE customer_spending_work AS
SELECT customer_id, SUM(order_total) AS total_spent
FROM orders
WHERE order_status = 'completed'
GROUP BY customer_id;

SELECT c.customer_name, w.total_spent
FROM customer_spending_work AS w
JOIN customers AS c USING (customer_id)
WHERE w.total_spent > 20000
ORDER BY w.total_spent DESC;
```

## Exercise 21 — Add an index to a temporary table

**Task:** Create a temporary table of completed orders and add an index on customer ID.

```sql
CREATE TEMP TABLE completed_orders_indexed AS
SELECT *
FROM orders
WHERE order_status = 'completed';

CREATE INDEX idx_completed_orders_indexed_customer
ON completed_orders_indexed (customer_id);

ANALYZE completed_orders_indexed;
```

## Exercise 22 — Find gaps between customer orders

**Task:** Display the number of days since each customer's previous order.

```sql
WITH order_gaps AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        LAG(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS previous_order_date
    FROM orders
)
SELECT
    customer_id,
    order_id,
    order_date,
    previous_order_date,
    order_date - previous_order_date AS days_between_orders
FROM order_gaps
WHERE previous_order_date IS NOT NULL
ORDER BY customer_id, order_date;
```

## Exercise 23 — Top customer in each city

**Task:** Find the customer with the highest completed-order spending in each city.

```sql
WITH customer_totals AS (
    SELECT c.customer_id,
           c.customer_name,
           c.city,
           SUM(o.order_total) AS total_spent
    FROM customers AS c
    JOIN orders AS o USING (customer_id)
    WHERE o.order_status = 'completed'
    GROUP BY c.customer_id, c.customer_name, c.city
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY city
               ORDER BY total_spent DESC, customer_id
           ) AS rn
    FROM customer_totals
)
SELECT city, customer_name, total_spent
FROM ranked
WHERE rn = 1
ORDER BY city;
```

## Exercise 24 — Combined CTE and window function

**Task:** Calculate each department's average salary and rank departments by that average.

```sql
WITH department_averages AS (
    SELECT
        d.department_id,
        d.department_name,
        AVG(e.salary) AS average_salary
    FROM departments AS d
    JOIN employees AS e USING (department_id)
    GROUP BY d.department_id, d.department_name
)
SELECT
    department_name,
    ROUND(average_salary, 2) AS average_salary,
    DENSE_RANK() OVER (ORDER BY average_salary DESC) AS department_rank
FROM department_averages
ORDER BY department_rank, department_name;
```

---

# 13. Quick Revision Reference

## 13.1 CTE syntax

```sql
WITH first_stage AS (
    SELECT ...
),
second_stage AS (
    SELECT ... FROM first_stage
)
SELECT ...
FROM second_stage;
```

## 13.2 Recursive CTE syntax

```sql
WITH RECURSIVE hierarchy AS (
    SELECT ... -- anchor
    UNION ALL
    SELECT ... -- recursive member references hierarchy
    FROM source_table
    JOIN hierarchy ON ...
    WHERE ... -- termination condition
)
SELECT * FROM hierarchy;
```

## 13.3 Window-function syntax

```sql
function_name(expression) OVER (
    PARTITION BY group_column
    ORDER BY sort_column
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
)
```

## 13.4 Important window functions

| Function | Purpose |
|---|---|
| `ROW_NUMBER()` | Unique sequential row number |
| `RANK()` | Ranking with gaps after ties |
| `DENSE_RANK()` | Ranking without gaps after ties |
| `NTILE(n)` | Divide rows into approximately equal buckets |
| `LAG()` | Access a preceding row's value |
| `LEAD()` | Access a following row's value |
| `FIRST_VALUE()` | First value in the frame |
| `LAST_VALUE()` | Last value in the frame |
| `NTH_VALUE()` | Nth value in the frame |
| `PERCENT_RANK()` | Relative rank from 0 to 1 |
| `CUME_DIST()` | Cumulative distribution from 0 to 1 |

## 13.5 Window-frame boundaries

| Boundary | Meaning |
|---|---|
| `UNBOUNDED PRECEDING` | Start of partition |
| `n PRECEDING` | n rows/groups/range units before current position, depending on frame type |
| `CURRENT ROW` | Current row or current peer group, depending on frame type |
| `n FOLLOWING` | n rows/groups/range units after current position, depending on frame type |
| `UNBOUNDED FOLLOWING` | End of partition |

## 13.6 Temporary-table syntax

```sql
CREATE TEMP TABLE table_name AS
SELECT ...;

SELECT * FROM table_name;

DROP TABLE IF EXISTS table_name;
```

## 13.7 Remember these distinctions

- `GROUP BY` reduces rows to groups; window functions preserve detail rows.
- `PARTITION BY` creates independent windows; it does not itself collapse rows.
- `ORDER BY` inside `OVER` controls window calculation order, not final output order.
- `ROW_NUMBER()` gives unique sequence numbers; `RANK()` and `DENSE_RANK()` preserve ties.
- A CTE lasts for one statement; a temporary table can last for the session.
- A recursive CTE needs an anchor and a recursive member with a termination strategy.
- `LAST_VALUE()` often needs an explicit full-partition frame.
- A window value must generally be filtered in an outer query, not directly in `WHERE`.

---

# 14. Completion Checklist

You should be able to explain and use each of the following without simply copying an example.

## Common Table Expressions

- [ ] Explain what a CTE is and why it is used.
- [ ] Write a basic `WITH` query.
- [ ] Define and use multiple CTEs in one statement.
- [ ] Give CTE columns clear names.
- [ ] Use a CTE with joins, filtering, and aggregation.
- [ ] Explain the scope of a CTE.
- [ ] Understand PostgreSQL's `MATERIALIZED` and `NOT MATERIALIZED` options at a high level.
- [ ] Use a data-modifying CTE with `RETURNING` safely.

## Recursive CTEs

- [ ] Identify the anchor member and recursive member.
- [ ] Generate a number or date sequence recursively.
- [ ] Traverse an employee hierarchy.
- [ ] Explain why a recursive query needs a stopping condition.
- [ ] Understand basic cycle detection and depth limits.
- [ ] Distinguish `UNION` from `UNION ALL` in recursive queries.

## Window Functions

- [ ] Explain the purpose of `OVER`.
- [ ] Use `PARTITION BY` and `ORDER BY` correctly.
- [ ] Explain why a window function preserves rows while `GROUP BY` collapses groups.
- [ ] Use `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` correctly.
- [ ] Find top N rows per group.
- [ ] Use `LAG()` and `LEAD()` for row-to-row comparisons.
- [ ] Use `FIRST_VALUE()` and `LAST_VALUE()` with a suitable frame.
- [ ] Use `NTILE()`, `PERCENT_RANK()`, and `CUME_DIST()`.
- [ ] Calculate running totals and moving averages.
- [ ] Explain the difference between window ordering and final result ordering.

## Window Frames

- [ ] Explain what a window frame is.
- [ ] Distinguish `ROWS`, `RANGE`, and `GROUPS`.
- [ ] Understand `UNBOUNDED PRECEDING`, `CURRENT ROW`, and `UNBOUNDED FOLLOWING`.
- [ ] Write a three-row moving average.
- [ ] Correct the common `LAST_VALUE()` frame mistake.

## Temporary Tables

- [ ] Create a temporary table using `CREATE TEMP TABLE`.
- [ ] Create and populate a temporary table using `AS SELECT`.
- [ ] Reuse it across multiple statements in one session.
- [ ] Explain session-local visibility.
- [ ] Explain `ON COMMIT PRESERVE ROWS`, `DELETE ROWS`, and `DROP`.
- [ ] Add an index and use `ANALYZE` when appropriate.
- [ ] Drop a temporary table safely.

## Overall understanding

- [ ] Choose between a subquery, CTE, window function, and temporary table based on the problem.
- [ ] Combine CTEs and window functions in a multi-stage analytical query.
- [ ] Read a basic PostgreSQL `EXPLAIN` plan.
- [ ] Verify row counts, tie handling, `NULL` behaviour, and ordering before trusting a result.

---

**End of Folder 7 — Advanced SQL Notes**
