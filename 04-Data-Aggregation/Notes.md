# Data Aggregation in SQL — Complete Notes

> **Purpose:** A structured learning and revision reference for the topics in `04-Data-Aggregation`. All executable examples use **PostgreSQL** syntax.
>
> **Folder coverage:**
> 1. `01-Aggregate-Functions` — aggregate functions and summary calculations.
> 2. `02-GROUP-BY-And-HAVING` — grouping rows and filtering groups.
>
> These notes explain the concepts, syntax, behaviour, practical applications, common mistakes, and practice problems. They complement the repository's individual `.sql` lesson files; they do not replace running and experimenting with those scripts.

---

## Contents

1. What data aggregation means
2. The sample database used in examples
3. Aggregate functions
   - `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
   - `DISTINCT` inside aggregates
   - NULL behaviour
   - Numeric precision and result types
   - Filtering rows before aggregation
   - Aggregate expressions and aliases
4. `GROUP BY`
   - Grouping one or multiple columns
   - Grouping by expressions
   - Grouping and NULL values
   - Grouping rules and functional dependencies
5. `HAVING`
   - Filtering groups
   - `WHERE` versus `HAVING`
   - Combining both clauses
6. Query processing order
7. Aggregation patterns used in analytics
8. Conditional aggregation with `CASE`
9. PostgreSQL-specific features and considerations
10. Performance, indexes, and query-planning basics
11. Common mistakes and debugging
12. Practice exercises with solutions
13. Quick revision sheet
14. Completion checklist

---

# 1. What Is Data Aggregation?

Data aggregation is the process of combining multiple rows into a summary or a smaller set of results. Instead of examining every individual record, an aggregate query calculates useful information about a collection of records.

For example, a sales table may contain thousands of orders. Aggregation can answer questions such as:

- How many orders exist?
- What is the total revenue?
- What is the average order value?
- What is the highest-value order?
- How much revenue did each customer generate?
- Which product categories generated more than ₹50,000 in sales?

Aggregation is fundamental to reporting, dashboards, business intelligence, exploratory data analysis, and preparing datasets for machine-learning workflows.

### 1.1 Individual rows versus summary results

A normal `SELECT` query can return one output row for every matching input row. An aggregate query without `GROUP BY` generally returns one summary row for the entire filtered input, while an aggregate query with `GROUP BY` returns one summary row for each group.

```sql
-- Individual order values
SELECT order_id, customer_id, total_amount
FROM orders;

-- One summary for all orders
SELECT SUM(total_amount) AS total_revenue
FROM orders;

-- One summary per customer
SELECT customer_id, SUM(total_amount) AS customer_revenue
FROM orders
GROUP BY customer_id;
```

### 1.2 Two stages of aggregation

1. **Aggregate the entire result set:** calculate one summary for all rows.
2. **Aggregate each group:** divide rows into groups and calculate one summary per group.

`GROUP BY` determines the groups. Aggregate functions calculate values for the rows within each group. `HAVING` can then remove groups that do not meet a condition.

---

# 2. Sample Database Used in These Notes

The examples use a small retail schema. If your lesson scripts use different table or column names, translate the examples to match those scripts. The concepts remain the same.

```sql
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80),
    customer_type VARCHAR(20)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    status VARCHAR(20),
    total_amount NUMERIC(12, 2)
);

INSERT INTO customers
    (customer_id, customer_name, city, customer_type)
VALUES
    (1, 'Aarav', 'Ahmedabad', 'Regular'),
    (2, 'Diya', 'Mumbai', 'Premium'),
    (3, 'Kabir', 'Ahmedabad', 'Regular'),
    (4, 'Meera', 'Pune', 'Premium'),
    (5, 'Ishaan', 'Delhi', 'Regular');

INSERT INTO orders
    (order_id, customer_id, order_date, status, total_amount)
VALUES
    (101, 1, '2026-01-05', 'Completed', 1200.00),
    (102, 1, '2026-01-12', 'Completed', 800.00),
    (103, 2, '2026-01-15', 'Completed', 2500.00),
    (104, 2, '2026-02-02', 'Cancelled', 900.00),
    (105, 3, '2026-02-10', 'Completed', 1800.00),
    (106, 3, '2026-02-18', 'Pending', 700.00),
    (107, 4, '2026-03-01', 'Completed', 3200.00),
    (108, 4, '2026-03-08', 'Completed', 1500.00),
    (109, 1, '2026-03-11', 'Pending', 600.00);
```

Check the data before experimenting:

```sql
SELECT * FROM customers ORDER BY customer_id;
SELECT * FROM orders ORDER BY order_id;
```

The examples below use these tables unless another table is explicitly introduced. A production database may contain many more rows and additional business rules.

---

# 3. Aggregate Functions

An aggregate function takes values from multiple rows and returns a single calculated value for the input set or for each group.

The core SQL aggregate functions are:

| Function | Purpose | Example question |
|---|---|---|
| `COUNT()` | Counts rows or non-NULL values | How many orders are there? |
| `SUM()` | Adds numeric values | What is the total revenue? |
| `AVG()` | Calculates the arithmetic mean | What is the average order value? |
| `MIN()` | Returns the smallest value | What is the cheapest order? |
| `MAX()` | Returns the largest value | What is the most expensive order? |

Most aggregate functions ignore NULL input values. `COUNT(*)` is the important exception: it counts rows, whether or not their columns contain NULL.

## 3.1 COUNT()

`COUNT()` counts rows or non-NULL values, depending on the expression supplied.

### A. `COUNT(*)` — count all rows

```sql
SELECT COUNT(*) AS total_orders
FROM orders;
```

`COUNT(*)` counts every row returned by the `FROM` and `WHERE` stages. It does not inspect whether individual column values are NULL.

### B. `COUNT(column)` — count non-NULL values

```sql
SELECT COUNT(total_amount) AS orders_with_amount
FROM orders;
```

This counts only rows where `total_amount` is not NULL. It does not count NULL values.

### C. `COUNT(DISTINCT column)` — count unique non-NULL values

```sql
SELECT COUNT(DISTINCT customer_id) AS customers_who_ordered
FROM orders;
```

This counts distinct non-NULL customer IDs appearing in the orders table. A customer who has no order is not counted.

### D. Count rows matching a condition

```sql
SELECT COUNT(*) AS completed_orders
FROM orders
WHERE status = 'Completed';
```

Use `WHERE` to filter the rows first, then count the remaining rows.

### COUNT comparison

| Expression | What it counts |
|---|---|
| `COUNT(*)` | All rows in the input set |
| `COUNT(column)` | Rows where that column is not NULL |
| `COUNT(DISTINCT column)` | Unique non-NULL values in that column |

**Important:** `COUNT(column)` does not mean “count the number of different values.” Use `COUNT(DISTINCT column)` for that.

## 3.2 SUM()

`SUM()` adds all non-NULL numeric values in the input set.

```sql
SELECT SUM(total_amount) AS total_order_value
FROM orders;
```

### SUM after filtering

```sql
SELECT SUM(total_amount) AS completed_revenue
FROM orders
WHERE status = 'Completed';
```

This calculates the sum only for completed orders.

### SUM with an expression

```sql
SELECT SUM(quantity * unit_price) AS gross_sales
FROM order_items;
```

The expression is evaluated for each qualifying row, and its values are added.

### SUM and NULL

- NULL input values are ignored.
- If there are no non-NULL input values, `SUM()` returns NULL, not zero.
- Use `COALESCE(SUM(column), 0)` when the required report should display zero instead of NULL.

```sql
SELECT COALESCE(SUM(total_amount), 0) AS total_amount
FROM orders
WHERE status = 'Refunded';
```

The query returns zero if no qualifying non-NULL amounts exist.

## 3.3 AVG()

`AVG()` calculates the arithmetic mean of non-NULL numeric values.

Formula:

\[
\text{Average} = \frac{\text{Sum of included values}}{\text{Number of included values}}
\]

```sql
SELECT AVG(total_amount) AS average_order_value
FROM orders;
```

The function ignores NULL values. Its denominator is the number of non-NULL values, not necessarily the total number of rows.

### Average after filtering

```sql
SELECT AVG(total_amount) AS average_completed_order
FROM orders
WHERE status = 'Completed';
```

### Average and integer division

PostgreSQL's `AVG(integer_column)` returns a numeric result rather than truncating the average to an integer. However, ordinary division between integer expressions can produce integer division, so be careful when calculating an average manually.

```sql
-- Potentially integer division when both expressions are integers
SELECT SUM(quantity) / COUNT(*)
FROM order_items;

-- Explicit decimal arithmetic
SELECT SUM(quantity)::NUMERIC / COUNT(*)
FROM order_items;
```

Prefer `AVG()` for a normal arithmetic mean unless a different formula is required.

## 3.4 MIN()

`MIN()` returns the smallest non-NULL value.

```sql
SELECT MIN(total_amount) AS smallest_order
FROM orders;
```

It works with values that have an ordering, including numbers, dates, timestamps, and text under the applicable collation.

```sql
SELECT MIN(order_date) AS first_order_date
FROM orders;
```

For text, “smallest” means first according to the database's sort order; it does not mean shortest text or most meaningful name.

## 3.5 MAX()

`MAX()` returns the largest non-NULL value.

```sql
SELECT MAX(total_amount) AS largest_order
FROM orders;
```

It can also be used with dates and timestamps:

```sql
SELECT MAX(order_date) AS latest_order_date
FROM orders;
```

For text, it returns the value that sorts last under the applicable collation.

## 3.6 Using multiple aggregate functions together

A single query can calculate several summaries over the same input set.

```sql
SELECT
    COUNT(*) AS order_count,
    COUNT(total_amount) AS orders_with_amount,
    SUM(total_amount) AS total_value,
    AVG(total_amount) AS average_value,
    MIN(total_amount) AS minimum_value,
    MAX(total_amount) AS maximum_value
FROM orders;
```

This produces one row with six summary values.

## 3.7 DISTINCT inside aggregate functions

`DISTINCT` can be used inside an aggregate to remove duplicate input values before calculation.

```sql
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM orders;
```

```sql
SELECT SUM(DISTINCT total_amount) AS sum_of_unique_amounts
FROM orders;
```

The second query adds each distinct amount once. This is not the same as total sales: if two separate orders have the same amount, `SUM(DISTINCT total_amount)` counts that amount only once. Use it only when deduplicating values is genuinely the intended calculation.

PostgreSQL also supports multiple expressions in certain DISTINCT aggregate forms. For example, distinct combinations can be counted using a row expression:

```sql
SELECT COUNT(DISTINCT (customer_id, status))
FROM orders;
```

This counts unique non-NULL row combinations. Understand the exact NULL and row-expression behaviour before using it in business reporting.

## 3.8 NULL behaviour in aggregate functions

NULL represents an unknown or missing value. It is not the same as zero, an empty string, or the word `'NULL'`.

| Aggregate | Treatment of NULL |
|---|---|
| `COUNT(*)` | Counts the row even if some values are NULL |
| `COUNT(column)` | Ignores NULL values |
| `SUM(column)` | Ignores NULL values |
| `AVG(column)` | Ignores NULL values |
| `MIN(column)` | Ignores NULL values |
| `MAX(column)` | Ignores NULL values |

Example:

```sql
CREATE TEMP TABLE score_demo (
    score NUMERIC(5, 2)
);

INSERT INTO score_demo (score)
VALUES (80), (90), (NULL), (70);

SELECT
    COUNT(*) AS rows_count,
    COUNT(score) AS known_scores,
    SUM(score) AS score_sum,
    AVG(score) AS score_average,
    MIN(score) AS lowest_score,
    MAX(score) AS highest_score
FROM score_demo;
```

Expected interpretation:

- `rows_count` is 4.
- `known_scores` is 3.
- `score_sum` is 240.
- `score_average` is 80, because the NULL is excluded from the denominator.
- `lowest_score` is 70.
- `highest_score` is 90.

## 3.9 COALESCE with aggregates

`COALESCE(value1, value2, ...)` returns the first non-NULL argument. It is useful when a report needs a fallback value.

```sql
SELECT COALESCE(SUM(total_amount), 0) AS total_revenue
FROM orders
WHERE status = 'Unknown';
```

Do not automatically replace every NULL with zero. In some business contexts, “unknown” and “zero” mean different things. Choose a fallback only when it makes sense for the metric.

## 3.10 Aggregate functions and aliases

Aliases make output columns easier to understand.

```sql
SELECT
    SUM(total_amount) AS total_revenue,
    AVG(total_amount) AS average_order_value
FROM orders;
```

In PostgreSQL, a SELECT-list alias is generally available to `ORDER BY`, but not to `WHERE` or `HAVING` at the same query level. In `HAVING`, repeat the aggregate expression or place the aggregation in a subquery/CTE.

```sql
SELECT customer_id, SUM(total_amount) AS customer_total
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000
ORDER BY customer_total DESC;
```

---

# 4. GROUP BY

`GROUP BY` divides rows into groups that share the same value or combination of values. Aggregate functions then calculate a summary for each group.

Without `GROUP BY`, an aggregate query summarizes the entire filtered input. With `GROUP BY`, it summarizes each group separately.

## 4.1 Basic syntax

```sql
SELECT grouping_column, AGGREGATE_FUNCTION(value_column)
FROM table_name
[WHERE row_condition]
GROUP BY grouping_column;
```

Example: total order value per customer.

```sql
SELECT
    customer_id,
    SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC;
```

Each distinct `customer_id` becomes a group. The result contains one row per customer ID represented in the filtered `orders` table.

## 4.2 Grouping by one column

```sql
SELECT
    status,
    COUNT(*) AS number_of_orders
FROM orders
GROUP BY status
ORDER BY number_of_orders DESC;
```

This returns one row per status, such as Completed, Cancelled, and Pending.

Other examples:

```sql
-- Number of customers in each city
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city;

-- Average order value for each status
SELECT status, AVG(total_amount) AS average_amount
FROM orders
GROUP BY status;
```

## 4.3 Grouping by multiple columns

You can group by more than one column. Each unique combination of values forms a group.

```sql
SELECT
    customer_id,
    status,
    COUNT(*) AS order_count,
    SUM(total_amount) AS amount_total
FROM orders
GROUP BY customer_id, status
ORDER BY customer_id, status;
```

This creates groups such as:

- Customer 1 + Completed
- Customer 1 + Pending
- Customer 2 + Completed
- Customer 2 + Cancelled

Grouping by `customer_id, status` is different from grouping by either column alone.

## 4.4 Grouping by expressions

A grouping key can be an expression, such as extracting the year or month from a date.

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue
FROM orders
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY order_year;
```

Monthly aggregation:

```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS order_month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;
```

`DATE_TRUNC('month', ...)` returns the start of the month as a timestamp. Casting to `DATE` makes the displayed month key a date.

## 4.5 GROUP BY and NULL values

Rows with NULL in a grouping column are placed into the same NULL group.

```sql
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city;
```

If multiple customers have NULL for city, they appear together in one group. This does not mean NULL values are equal in every SQL comparison; grouping treats NULL grouping keys as belonging to the same group for grouping purposes.

## 4.6 The GROUP BY rule

When a query uses `GROUP BY`, every selected expression must generally be one of the following:

1. A grouping expression.
2. An aggregate expression.
3. An expression permitted by PostgreSQL's functional-dependency rules.

Invalid example:

```sql
-- Invalid in the ordinary case: customer_name is neither grouped nor aggregated
SELECT customer_id, customer_name, SUM(total_amount)
FROM orders
GROUP BY customer_id;
```

The `orders` table does not contain `customer_name` in this sample schema, but even if it did, selecting a non-grouped, non-aggregated column is generally invalid.

Correct approach: join to the customer table and group by the customer fields.

```sql
SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;
```

PostgreSQL can allow some ungrouped columns when it can establish a functional dependency, such as a column functionally dependent on a grouped primary key from the same table. For portable, easy-to-read SQL, explicitly group by the selected non-aggregate columns unless you have a clear reason not to.

## 4.7 GROUP BY does not guarantee result order

The order of groups is not guaranteed unless you specify `ORDER BY`.

```sql
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;
```

Do not assume the database will return groups alphabetically or in the order they appeared in the source table.

---

# 5. HAVING

`HAVING` filters groups after grouping and aggregation. It is commonly used when a condition depends on an aggregate value.

### Syntax

```sql
SELECT grouping_column, AGGREGATE_FUNCTION(value_column)
FROM table_name
[WHERE row_condition]
GROUP BY grouping_column
HAVING group_condition;
```

Example: show only customers whose total order value exceeds 2,000.

```sql
SELECT
    customer_id,
    SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000
ORDER BY total_spent DESC;
```

The database first forms customer groups, calculates each total, and then keeps only groups whose sum is greater than 2,000.

## 5.1 HAVING with COUNT

```sql
SELECT
    customer_id,
    COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 2;
```

This returns customers with at least two rows in `orders`.

## 5.2 HAVING with AVG

```sql
SELECT
    status,
    AVG(total_amount) AS average_amount
FROM orders
GROUP BY status
HAVING AVG(total_amount) > 1000;
```

Only status groups with an average order amount above 1,000 are returned.

## 5.3 HAVING with multiple conditions

```sql
SELECT
    customer_id,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 2
   AND SUM(total_amount) > 1500;
```

Both conditions must be true because they are joined by `AND`.

You can also use `OR`, parentheses, comparisons, and other valid expressions.

## 5.4 WHERE versus HAVING

This is one of the most important distinctions in SQL aggregation.

| `WHERE` | `HAVING` |
|---|---|
| Filters individual rows | Filters groups |
| Applied before grouping | Applied after grouping |
| Normally uses row-level conditions | Commonly uses aggregate conditions |
| Does not use aggregate functions at the same query level | Can use aggregate functions |

### Example using both

Question: For completed orders only, show customers whose completed-order total exceeds 1,500.

```sql
SELECT
    customer_id,
    SUM(total_amount) AS completed_total
FROM orders
WHERE status = 'Completed'
GROUP BY customer_id
HAVING SUM(total_amount) > 1500
ORDER BY completed_total DESC;
```

Step-by-step:

1. `FROM orders` identifies the source table.
2. `WHERE status = 'Completed'` removes non-completed orders.
3. `GROUP BY customer_id` creates one group per customer among the remaining rows.
4. `SUM(total_amount)` calculates each customer's completed-order total.
5. `HAVING` removes customer groups whose total is not greater than 1,500.
6. `ORDER BY` sorts the surviving groups.

### A common incorrect query

```sql
-- Incorrect: aggregate conditions do not belong in WHERE at this query level
SELECT customer_id, SUM(total_amount)
FROM orders
WHERE SUM(total_amount) > 2000
GROUP BY customer_id;
```

Correct:

```sql
SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000;
```

### Can HAVING be used without GROUP BY?

Yes. An aggregate query without `GROUP BY` forms one implicit group from the filtered input. `HAVING` can decide whether that single group is returned.

```sql
SELECT SUM(total_amount) AS total_revenue
FROM orders
HAVING SUM(total_amount) > 10000;
```

This returns one row if the total exceeds 10,000; otherwise, it returns no row. This form is valid but less common than `HAVING` with explicit groups.

---

# 6. Logical Query Processing Order

The written order of SQL clauses is not the same as the conceptual order in which the database processes them.

A useful simplified logical order is:

1. `FROM` and `JOIN` — identify and combine source rows.
2. `WHERE` — filter individual rows.
3. `GROUP BY` — form groups.
4. Aggregate calculations — calculate group summaries.
5. `HAVING` — filter groups.
6. `SELECT` — produce the selected output expressions.
7. `DISTINCT` — remove duplicate output rows, if requested.
8. `ORDER BY` — sort the output.
9. `LIMIT` / `OFFSET` — restrict the returned rows.

This is a conceptual model for understanding SQL, not a promise about the physical execution plan. PostgreSQL's optimizer may choose a different physical strategy while preserving query semantics.

### Why this order matters

- You cannot normally use an aggregate in `WHERE`, because row filtering happens before group aggregates are calculated.
- Use `HAVING` to filter aggregate results.
- A SELECT alias is not normally available to `WHERE` or `HAVING` at the same query level.
- `ORDER BY` can use a SELECT-list alias in PostgreSQL.

---

# 7. Practical Aggregation Patterns

These patterns show how aggregate functions, `GROUP BY`, `HAVING`, joins, and expressions work together in realistic analysis.

## 7.1 Total revenue by customer

```sql
SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_revenue
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC;
```

## 7.2 Number of orders by city

```sql
SELECT
    c.city,
    COUNT(o.order_id) AS order_count
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.city
ORDER BY order_count DESC;
```

Why `COUNT(o.order_id)` rather than `COUNT(*)`? With a `LEFT JOIN`, a customer with no matching order still contributes one joined row with NULL order columns. `COUNT(*)` would count that joined row; `COUNT(o.order_id)` ignores the NULL and counts only actual orders.

## 7.3 Customers with no orders

```sql
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) = 0;
```

This is a useful example of `LEFT JOIN`, `GROUP BY`, `COUNT`, and `HAVING` working together.

## 7.4 Monthly revenue

```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    SUM(total_amount) AS revenue
FROM orders
WHERE status = 'Completed'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

## 7.5 Status distribution

```sql
SELECT
    status,
    COUNT(*) AS number_of_orders,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_orders
FROM orders
GROUP BY status
ORDER BY number_of_orders DESC;
```

The window expression `SUM(COUNT(*)) OVER ()` calculates the total number of grouped orders across the result. Window functions are an advanced topic covered elsewhere in this repository; this example is an optional preview.

## 7.6 Revenue range and average

```sql
SELECT
    MIN(total_amount) AS minimum_order,
    MAX(total_amount) AS maximum_order,
    AVG(total_amount) AS average_order,
    MAX(total_amount) - MIN(total_amount) AS order_value_range
FROM orders
WHERE status = 'Completed';
```

## 7.7 Aggregate after joining tables

```sql
SELECT
    c.customer_type,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS revenue
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
   AND o.status = 'Completed'
GROUP BY c.customer_type
ORDER BY revenue DESC;
```

The status condition is in the `ON` clause so customers remain in the result even if they have no completed orders. Moving that condition to `WHERE` would remove rows with no matching order and effectively change the outer-join behaviour.

---

# 8. Conditional Aggregation with CASE

Conditional aggregation calculates multiple metrics from different subsets of rows in one grouped query. It commonly uses `CASE` inside an aggregate function.

## 8.1 Count orders by status in separate columns

```sql
SELECT
    customer_id,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE status = 'Completed') AS completed_orders,
    COUNT(*) FILTER (WHERE status = 'Pending') AS pending_orders,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled_orders
FROM orders
GROUP BY customer_id
ORDER BY customer_id;
```

PostgreSQL supports the aggregate `FILTER (WHERE ...)` clause. It applies a condition to the input of that aggregate without filtering the entire query.

Equivalent CASE-based pattern:

```sql
SELECT
    customer_id,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) AS pending_orders
FROM orders
GROUP BY customer_id;
```

## 8.2 Sum revenue by status

```sql
SELECT
    customer_id,
    SUM(CASE WHEN status = 'Completed' THEN total_amount ELSE 0 END)
        AS completed_revenue,
    SUM(CASE WHEN status = 'Pending' THEN total_amount ELSE 0 END)
        AS pending_revenue
FROM orders
GROUP BY customer_id;
```

If the `ELSE` is omitted, a CASE expression returns NULL when no condition matches. Since `SUM` ignores NULL values, this can also work, but explicit `ELSE 0` often makes the intended result easier to understand. Consider NULL input amounts separately: `ELSE 0` does not turn a NULL amount on a matching row into zero.

## 8.3 FILTER versus CASE

| `FILTER` | `CASE` inside aggregate |
|---|---|
| PostgreSQL-supported aggregate syntax | Standard conditional expression used inside an aggregate |
| Clearly attaches a condition to one aggregate | Can transform each row's value before aggregation |
| Very readable for conditional counts/sums | More portable across database systems |

Examples:

```sql
COUNT(*) FILTER (WHERE status = 'Completed')
```

```sql
SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END)
```

Choose the form that makes the logic clearest and fits the target DBMS.

---

# 9. PostgreSQL-Specific Features and Considerations

## 9.1 FILTER clause

PostgreSQL allows a condition to be applied to the input of an aggregate using `FILTER`.

```sql
SELECT
    COUNT(*) AS all_orders,
    COUNT(*) FILTER (WHERE status = 'Completed') AS completed_orders
FROM orders;
```

## 9.2 Ordered-set aggregates (advanced preview)

PostgreSQL supports ordered-set aggregate functions such as `percentile_cont` and `percentile_disc`. These are useful for medians and percentiles.

```sql
SELECT
    percentile_cont(0.5) WITHIN GROUP (ORDER BY total_amount)
        AS median_order_value
FROM orders;
```

- `percentile_cont` can interpolate between adjacent values.
- `percentile_disc` returns an actual value from the ordered input set.

These are beyond the core beginner aggregation topics, but are useful in analytics.

## 9.3 GROUPING SETS, ROLLUP, and CUBE (advanced preview)

PostgreSQL supports multiple grouping levels in one query.

`GROUPING SETS` explicitly requests multiple grouping combinations:

```sql
SELECT
    customer_id,
    status,
    SUM(total_amount) AS amount
FROM orders
GROUP BY GROUPING SETS (
    (customer_id, status),
    (customer_id),
    ()
);
```

`ROLLUP` creates hierarchical subtotals:

```sql
SELECT
    customer_id,
    status,
    SUM(total_amount) AS amount
FROM orders
GROUP BY ROLLUP (customer_id, status);
```

`CUBE` creates subtotals for all combinations of the listed grouping columns:

```sql
SELECT
    customer_id,
    status,
    SUM(total_amount) AS amount
FROM orders
GROUP BY CUBE (customer_id, status);
```

Subtotal rows can contain NULL in grouping columns. Such NULLs may represent a subtotal level rather than missing source data. PostgreSQL's `GROUPING()` function can help distinguish these cases.

These features are optional advanced material; understand ordinary `GROUP BY` and `HAVING` first.

---

# 10. Performance and Query-Planning Basics

Aggregation can be computationally expensive on large datasets because the database may need to scan many rows, form groups, and calculate summaries.

## 10.1 Filter early when logically correct

If a condition applies to individual rows, use `WHERE` so rows that cannot contribute are removed before aggregation.

```sql
SELECT customer_id, SUM(total_amount)
FROM orders
WHERE order_date >= DATE '2026-01-01'
GROUP BY customer_id;
```

This is not a suggestion to move group-level conditions from `HAVING` to `WHERE`; the two clauses have different meanings.

## 10.2 Indexes can help filtering and grouping

An index may help PostgreSQL locate rows efficiently for selective filters or support certain ordering/grouping strategies. Whether an index improves a particular aggregate query depends on table size, data distribution, selectivity, query shape, and the planner's cost estimates.

Example index:

```sql
CREATE INDEX idx_orders_status ON orders(status);
```

A composite index may help queries filtering by status and date:

```sql
CREATE INDEX idx_orders_status_date
ON orders(status, order_date);
```

Do not create indexes automatically for every GROUP BY column. Indexes use storage and add work to inserts, updates, and deletes. Measure before adding them.

## 10.3 EXPLAIN and EXPLAIN ANALYZE

Use `EXPLAIN` to inspect the plan PostgreSQL expects to use:

```sql
EXPLAIN
SELECT customer_id, SUM(total_amount)
FROM orders
GROUP BY customer_id;
```

Use `EXPLAIN ANALYZE` to execute the query and show actual runtime information:

```sql
EXPLAIN ANALYZE
SELECT customer_id, SUM(total_amount)
FROM orders
GROUP BY customer_id;
```

`EXPLAIN ANALYZE` really runs the statement. Be cautious with statements that modify data; for a SELECT query it performs the read query and reports actual execution details.

## 10.4 Common physical aggregation strategies

PostgreSQL may use strategies such as:

- **HashAggregate:** builds a hash table of groups and aggregate state.
- **GroupAggregate:** processes rows ordered by grouping keys.
- **Partial / Final Aggregate:** parallel plans may calculate partial results and combine them.

These are execution-plan concepts, not different SQL commands. The optimizer chooses a plan based on cost and available resources.

---

# 11. Common Mistakes and How to Avoid Them

## Mistake 1: Using WHERE for an aggregate condition

Incorrect:

```sql
SELECT customer_id, SUM(total_amount)
FROM orders
WHERE SUM(total_amount) > 2000
GROUP BY customer_id;
```

Correct:

```sql
SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000;
```

## Mistake 2: Selecting a non-grouped column

Incorrect in the ordinary case:

```sql
SELECT customer_id, status, SUM(total_amount)
FROM orders
GROUP BY customer_id;
```

Correct if you want a total for each customer and status combination:

```sql
SELECT customer_id, status, SUM(total_amount)
FROM orders
GROUP BY customer_id, status;
```

## Mistake 3: Confusing COUNT(*) with COUNT(column)

`COUNT(*)` counts rows. `COUNT(column)` ignores rows where that column is NULL. Pick the expression based on the exact question.

## Mistake 4: Treating NULL as zero

`SUM()` and `AVG()` ignore NULL values. If the reporting requirement calls for zero when no values exist, use `COALESCE` deliberately.

## Mistake 5: Using SUM(DISTINCT ...) to fix duplicate join rows

`SUM(DISTINCT amount)` removes repeated numeric values, not duplicate business records. It can undercount legitimate transactions that happen to share the same amount. Fix the join or aggregate at the correct grain instead.

## Mistake 6: Forgetting that joins can multiply rows

If a customer has multiple orders and multiple related records in another one-to-many table, joining both detail tables can multiply rows and inflate sums. Aggregate each detail table at the appropriate level before joining when necessary.

## Mistake 7: Assuming GROUP BY sorts results

Always use `ORDER BY` when output order matters.

## Mistake 8: Counting the nullable side of a LEFT JOIN with COUNT(*)

`COUNT(*)` counts the preserved left-side row even when no right-side match exists. Count a non-NULL key from the right table, such as `COUNT(o.order_id)`, to count matches.

## Mistake 9: Confusing an average of rows with an average of group averages

The average of averages is not generally equal to the overall average unless the groups have equal sizes or the calculation is weighted appropriately. For an overall average, aggregate the original observations or use a weighted average.

## Mistake 10: Forgetting currency precision

For financial values, use an appropriate `NUMERIC(p, s)` type rather than approximate floating-point types when exact decimal arithmetic is required. Rounding for display is not the same as changing the stored value.

---

# 12. Practice Exercises with Solutions

Use the sample `customers` and `orders` tables from Section 2. Try each question yourself before reading its solution.

## Beginner exercises

### Exercise 1 — Count all orders

**Question:** How many rows are in the orders table?

```sql
SELECT COUNT(*) AS total_orders
FROM orders;
```

### Exercise 2 — Calculate total order value

```sql
SELECT SUM(total_amount) AS total_order_value
FROM orders;
```

### Exercise 3 — Find the average order amount

```sql
SELECT AVG(total_amount) AS average_order_value
FROM orders;
```

### Exercise 4 — Find minimum and maximum order values

```sql
SELECT
    MIN(total_amount) AS minimum_amount,
    MAX(total_amount) AS maximum_amount
FROM orders;
```

### Exercise 5 — Count distinct customers who placed orders

```sql
SELECT COUNT(DISTINCT customer_id) AS ordering_customers
FROM orders;
```

## Intermediate exercises

### Exercise 6 — Count orders for each status

```sql
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;
```

### Exercise 7 — Calculate total spending by customer

```sql
SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC;
```

### Exercise 8 — Find each customer's average order value

```sql
SELECT customer_id, AVG(total_amount) AS average_order_value
FROM orders
GROUP BY customer_id
ORDER BY customer_id;
```

### Exercise 9 — Find customers with at least two orders

```sql
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 2;
```

### Exercise 10 — Find statuses with more than two orders

```sql
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
HAVING COUNT(*) > 2;
```

### Exercise 11 — Calculate completed revenue by customer

```sql
SELECT customer_id, SUM(total_amount) AS completed_revenue
FROM orders
WHERE status = 'Completed'
GROUP BY customer_id
ORDER BY completed_revenue DESC;
```

### Exercise 12 — Find customers whose completed revenue exceeds 1,500

```sql
SELECT customer_id, SUM(total_amount) AS completed_revenue
FROM orders
WHERE status = 'Completed'
GROUP BY customer_id
HAVING SUM(total_amount) > 1500;
```

## Advanced practice

### Exercise 13 — Count each customer's orders by status

```sql
SELECT
    customer_id,
    status,
    COUNT(*) AS order_count
FROM orders
GROUP BY customer_id, status
ORDER BY customer_id, status;
```

### Exercise 14 — Find customers with no orders

```sql
SELECT
    c.customer_id,
    c.customer_name
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) = 0;
```

### Exercise 15 — Show order count and revenue by city

```sql
SELECT
    c.city,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS revenue
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.city
ORDER BY revenue DESC;
```

### Exercise 16 — Find the first and latest order dates

```sql
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS latest_order_date
FROM orders;
```

### Exercise 17 — Count completed and pending orders per customer

```sql
SELECT
    customer_id,
    COUNT(*) FILTER (WHERE status = 'Completed') AS completed_count,
    COUNT(*) FILTER (WHERE status = 'Pending') AS pending_count
FROM orders
GROUP BY customer_id;
```

### Exercise 18 — Find customers with at least two completed orders and completed revenue above 1,000

```sql
SELECT
    customer_id,
    COUNT(*) AS completed_order_count,
    SUM(total_amount) AS completed_revenue
FROM orders
WHERE status = 'Completed'
GROUP BY customer_id
HAVING COUNT(*) >= 2
   AND SUM(total_amount) > 1000;
```

### Exercise 19 — Calculate monthly completed revenue

```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    SUM(total_amount) AS revenue
FROM orders
WHERE status = 'Completed'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

### Exercise 20 — Find the highest total-spending customer

```sql
SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 1;
```

Note: `LIMIT 1` returns one row. If multiple customers tie for the highest total, this query returns only one of them. To return all ties, use a ranking/window-function approach or compare totals to the maximum grouped total in a subquery.

---

# 13. Quick Revision Sheet

## Aggregate functions

| Function | Meaning | Example |
|---|---|---|
| `COUNT(*)` | Count all rows | `COUNT(*)` |
| `COUNT(column)` | Count non-NULL values | `COUNT(total_amount)` |
| `COUNT(DISTINCT column)` | Count unique non-NULL values | `COUNT(DISTINCT customer_id)` |
| `SUM(column)` | Add non-NULL numeric values | `SUM(total_amount)` |
| `AVG(column)` | Mean of non-NULL numeric values | `AVG(total_amount)` |
| `MIN(column)` | Smallest non-NULL value | `MIN(order_date)` |
| `MAX(column)` | Largest non-NULL value | `MAX(order_date)` |

## Aggregation clause order

```sql
SELECT grouping_column, AGGREGATE_FUNCTION(value_column)
FROM table_name
WHERE row_condition
GROUP BY grouping_column
HAVING aggregate_condition
ORDER BY output_column
LIMIT number_of_rows;
```

Remember:

- `WHERE` filters rows before grouping.
- `GROUP BY` forms groups.
- Aggregate functions calculate summaries.
- `HAVING` filters groups after aggregation.
- `ORDER BY` sorts the final result.
- `LIMIT` restricts how many rows are returned.

## Important distinctions

| Concept | Remember |
|---|---|
| Aggregate without GROUP BY | One summary for the input set (subject to HAVING) |
| Aggregate with GROUP BY | One summary per group |
| WHERE | Row-level filtering |
| HAVING | Group-level filtering |
| COUNT(*) | Counts rows, including rows with NULL columns |
| COUNT(column) | Counts only non-NULL values |
| SUM(NULL values only) | Returns NULL |
| GROUP BY output order | Not guaranteed without ORDER BY |
| Multiple grouping columns | One group per unique combination |

---

# 14. Completion Checklist

You should be able to explain and use each of the following without simply copying an example.

## Aggregate functions

- [ ] Explain what data aggregation means and why it is used.
- [ ] Use `COUNT(*)` to count rows.
- [ ] Explain the difference between `COUNT(*)` and `COUNT(column)`.
- [ ] Use `COUNT(DISTINCT column)` to count unique values.
- [ ] Use `SUM()` to calculate totals.
- [ ] Use `AVG()` to calculate averages.
- [ ] Use `MIN()` and `MAX()` to find boundary values.
- [ ] Combine multiple aggregate functions in one query.
- [ ] Explain how aggregate functions handle NULL values.
- [ ] Use `COALESCE()` when a NULL aggregate result should display as zero.

## GROUP BY and HAVING

- [ ] Explain how `GROUP BY` creates groups.
- [ ] Group data by one column.
- [ ] Group data by multiple columns.
- [ ] Group by a date or another expression.
- [ ] Explain how NULL grouping keys behave.
- [ ] Follow the SELECT/GROUP BY rules.
- [ ] Explain why GROUP BY does not guarantee output order.
- [ ] Use `HAVING` to filter groups.
- [ ] Clearly distinguish `WHERE` from `HAVING`.
- [ ] Combine `WHERE`, `GROUP BY`, and `HAVING` in one query.
- [ ] Aggregate data after a JOIN without accidentally multiplying values.
- [ ] Use conditional aggregation with `CASE` or PostgreSQL's `FILTER` clause.

## Practical confidence

- [ ] Calculate total and average revenue by customer.
- [ ] Calculate counts and totals by status or category.
- [ ] Calculate monthly summaries.
- [ ] Find groups that meet a minimum count or total.
- [ ] Identify customers with no matching orders using a LEFT JOIN and HAVING.
- [ ] Read a basic aggregate query plan using `EXPLAIN`.
- [ ] Complete the practice exercises independently.

---

**End of Folder 4 Notes — Data Aggregation**
