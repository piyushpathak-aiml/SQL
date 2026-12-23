# SQL Functions and Expressions — Complete Notes

> **Study reference:** These notes explain the concepts represented by the five topic folders in `05-SQL-Functions-And-Expressions`. Examples use **PostgreSQL** syntax. They are intended for learning, practice, and revision alongside the repository's `.sql` files.

## Folder coverage

1. `01-NULL-And-COALESCE` — NULL, three-valued logic, `IS NULL`, `COALESCE`, `NULLIF`, and NULL-safe query patterns.
2. `02-Conditional-Logic` — `CASE`, conditional expressions, `GREATEST`, `LEAST`, and conditional calculations.
3. `03-String-Functions` — string operators, text functions, pattern matching, formatting, splitting, and regular expressions.
4. `04-Numeric-Functions` — arithmetic, rounding, precision, mathematical functions, and safe numeric calculations.
5. `05-Date-And-Time-Functions` — date/time types, current timestamps, extraction, truncation, intervals, arithmetic, formatting, and time-zone awareness.

---

# 1. Understanding SQL Functions and Expressions

## 1.1 What is an expression?

An **expression** is a combination of values, column references, operators, and functions that produces a value.

```sql
SELECT
    10 + 5 AS addition,
    price * quantity AS line_total,
    UPPER(customer_name) AS customer_name_upper
FROM order_items;
```

Examples:

- `10 + 5` — arithmetic expression.
- `price * quantity` — expression using columns.
- `UPPER(customer_name)` — function call.
- `CASE WHEN quantity > 10 THEN 'Bulk' ELSE 'Regular' END` — conditional expression.

Expressions can appear in `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, `HAVING`, and other SQL clauses, subject to each clause's rules.

## 1.2 What is a SQL function?

A **function** accepts zero or more arguments, performs an operation, and returns a value. Functions may transform text, calculate numbers, work with dates, handle NULLs, or perform many other tasks.

```sql
SELECT
    UPPER('postgresql') AS upper_text,
    ROUND(19.876, 2) AS rounded_number,
    CURRENT_DATE AS today;
```

A function call generally follows this pattern:

```sql
FUNCTION_NAME(argument_1, argument_2, ...)
```

The number and types of arguments depend on the function. PostgreSQL also supports function overloading, meaning a function name may have different valid signatures.

## 1.3 Why functions matter

Functions help you:

- Standardise inconsistent values before analysis.
- Handle missing or unknown data safely.
- Create labels and categories from business rules.
- Calculate discounts, taxes, margins, and other metrics.
- Extract useful information from dates and timestamps.
- Format output for reports.
- Reduce repetitive application-side processing.

## 1.4 A reusable practice dataset

The following examples use these illustrative tables. Create them in a practice schema or adapt the names to your own database. Run the setup once; do not recreate the tables before every query.

```sql
CREATE TABLE IF NOT EXISTS customers_demo (
    customer_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city          VARCHAR(80),
    email         VARCHAR(150),
    birth_date    DATE,
    credit_limit  NUMERIC(12, 2),
    status        VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS orders_demo (
    order_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id   INTEGER REFERENCES customers_demo(customer_id),
    order_date    TIMESTAMP,
    shipped_at    TIMESTAMP,
    amount        NUMERIC(12, 2),
    discount      NUMERIC(5, 2),
    status        VARCHAR(20)
);

INSERT INTO customers_demo
    (customer_name, city, email, birth_date, credit_limit, status)
VALUES
    ('Aarav Shah', 'Ahmedabad', 'aarav@example.com', DATE '2003-05-14', 50000, 'Active'),
    ('Meera Patel', 'Vadodara', NULL, DATE '2001-11-22', 35000, 'Active'),
    ('Kabir Desai', NULL, 'kabir@example.com', NULL, NULL, 'Inactive'),
    ('Sara Khan', 'Surat', 'sara@example.com', DATE '1999-02-08', 75000, 'Active'),
    ('Riya Mehta', 'Ahmedabad', 'riya@example.com', DATE '2004-08-30', 25000, NULL)
ON CONFLICT DO NOTHING;

INSERT INTO orders_demo
    (customer_id, order_date, shipped_at, amount, discount, status)
VALUES
    (1, TIMESTAMP '2026-01-05 10:30:00', TIMESTAMP '2026-01-06 14:00:00', 12000, 10, 'Shipped'),
    (1, TIMESTAMP '2026-02-12 09:15:00', NULL, 8500, NULL, 'Processing'),
    (2, TIMESTAMP '2026-02-15 16:45:00', TIMESTAMP '2026-02-17 11:00:00', 22000, 5, 'Shipped'),
    (3, TIMESTAMP '2026-03-01 12:00:00', NULL, 5000, 0, 'Cancelled'),
    (4, TIMESTAMP '2026-03-10 08:00:00', TIMESTAMP '2026-03-11 10:30:00', 45000, 15, 'Shipped');
```

**Note:** `ON CONFLICT DO NOTHING` prevents duplicate inserts only when a relevant uniqueness/exclusion conflict exists. In this example the generated identity IDs differ on repeated runs, so it does not make the sample data fully idempotent. For a repeatable lab, clear the demo tables first or use a stable unique key and an appropriate conflict target.

---

# 2. NULL and COALESCE

## 2.1 What is NULL?

`NULL` represents the absence of a known value. It may mean that information is missing, unknown, not supplied, or not applicable. NULL is **not** the same as:

- `0` — a known numeric value.
- `''` — an empty string.
- `'NULL'` — ordinary text containing the word NULL.
- `FALSE` — a known Boolean value.

Examples:

```sql
SELECT
    NULL AS unknown_value,
    0 AS zero_value,
    '' AS empty_text,
    'NULL' AS text_null,
    FALSE AS false_value;
```

These values have different meanings and must not be treated as interchangeable.

## 2.2 Why NULL needs special handling

SQL uses **three-valued logic** for conditions involving NULL:

- `TRUE`
- `FALSE`
- `UNKNOWN`

A comparison involving NULL normally produces UNKNOWN rather than TRUE or FALSE.

```sql
SELECT
    NULL = NULL AS equality_result,
    NULL <> 10 AS inequality_result,
    NULL > 5 AS greater_than_result;
```

The results are NULL/UNKNOWN, not TRUE. This is why `column = NULL` does not correctly find missing values.

## 2.3 IS NULL and IS NOT NULL

Use `IS NULL` to find rows where a value is missing, and `IS NOT NULL` to find rows where a value is present.

```sql
SELECT *
FROM customers_demo
WHERE email IS NULL;

SELECT *
FROM customers_demo
WHERE email IS NOT NULL;
```

Incorrect:

```sql
-- Does not correctly identify NULL values
SELECT *
FROM customers_demo
WHERE email = NULL;
```

Correct:

```sql
SELECT *
FROM customers_demo
WHERE email IS NULL;
```

## 2.4 NULL in WHERE conditions

`WHERE` keeps only rows for which its condition is TRUE. Rows for which the condition is FALSE or UNKNOWN are excluded.

```sql
-- Customers with a known credit limit greater than 30000
SELECT customer_name, credit_limit
FROM customers_demo
WHERE credit_limit > 30000;
```

A customer with a NULL credit limit does not pass this condition. If you want to include missing limits, state that explicitly:

```sql
SELECT customer_name, credit_limit
FROM customers_demo
WHERE credit_limit > 30000
   OR credit_limit IS NULL;
```

## 2.5 NULL with AND, OR, and NOT

Important truth patterns:

| Expression | Result |
|---|---|
| `TRUE AND UNKNOWN` | UNKNOWN |
| `FALSE AND UNKNOWN` | FALSE |
| `TRUE OR UNKNOWN` | TRUE |
| `FALSE OR UNKNOWN` | UNKNOWN |
| `NOT UNKNOWN` | UNKNOWN |

Test examples:

```sql
SELECT
    TRUE AND NULL AS true_and_unknown,
    FALSE AND NULL AS false_and_unknown,
    TRUE OR NULL AS true_or_unknown,
    FALSE OR NULL AS false_or_unknown,
    NOT NULL AS not_unknown;
```

This matters when combining filters. Do not assume a NULL condition behaves like FALSE in every logical expression.

## 2.6 COALESCE()

`COALESCE()` returns the first argument that is not NULL. It is useful for supplying a fallback value.

Syntax:

```sql
COALESCE(value_1, value_2, ..., fallback_value)
```

Examples:

```sql
SELECT
    customer_name,
    COALESCE(city, 'City not provided') AS city_display,
    COALESCE(email, 'No email available') AS email_display
FROM customers_demo;
```

Numeric example:

```sql
SELECT
    customer_name,
    COALESCE(credit_limit, 0) AS credit_limit_for_report
FROM customers_demo;
```

Calculation example:

```sql
SELECT
    order_id,
    amount,
    discount,
    amount * (1 - COALESCE(discount, 0) / 100.0) AS amount_after_discount
FROM orders_demo;
```

Without `COALESCE`, arithmetic involving a NULL discount would return NULL. Here, the business rule explicitly treats a missing discount as zero. Only use this replacement when that assumption is valid.

### Important properties of COALESCE

- It accepts two or more expressions.
- It returns the first non-NULL expression.
- Its arguments must be convertible to a common data type.
- It evaluates only as many arguments as needed to find the first non-NULL value.
- It does not modify the stored data; it changes the value returned by the query.

Type example:

```sql
SELECT COALESCE(NULL::INTEGER, 25) AS result;
```

If PostgreSQL cannot determine a compatible common type, use an explicit cast.

## 2.7 NULLIF()

`NULLIF(value_1, value_2)` returns NULL when the two arguments are equal; otherwise it returns `value_1`.

Syntax:

```sql
NULLIF(value_1, value_2)
```

Examples:

```sql
SELECT
    NULLIF(10, 10) AS same_values,
    NULLIF(10, 5) AS different_values;
```

A common use is preventing division by zero:

```sql
SELECT
    revenue,
    units_sold,
    revenue / NULLIF(units_sold, 0) AS revenue_per_unit
FROM sales_summary;
```

When `units_sold` is zero, `NULLIF(units_sold, 0)` becomes NULL, so the division returns NULL instead of raising a division-by-zero error.

Another example: treating a blank string as missing.

```sql
SELECT
    customer_name,
    COALESCE(NULLIF(TRIM(email), ''), 'Email unavailable') AS email_display
FROM customers_demo;
```

This handles both NULL and strings that become empty after trimming.

## 2.8 Combining COALESCE and NULLIF

```sql
SELECT
    customer_name,
    COALESCE(NULLIF(TRIM(city), ''), 'Unknown city') AS city_display
FROM customers_demo;
```

Order of operations:

1. `TRIM(city)` removes leading and trailing spaces.
2. `NULLIF(..., '')` changes an empty result into NULL.
3. `COALESCE(..., 'Unknown city')` supplies the fallback.

## 2.9 NULL in aggregate functions

Most standard aggregate functions ignore NULL inputs:

- `COUNT(*)` counts rows.
- `COUNT(column)` counts non-NULL values in that column.
- `SUM(column)` adds non-NULL values.
- `AVG(column)` averages non-NULL values.
- `MIN(column)` and `MAX(column)` ignore NULL values.

```sql
SELECT
    COUNT(*) AS total_customers,
    COUNT(credit_limit) AS customers_with_limit,
    AVG(credit_limit) AS average_known_limit
FROM customers_demo;
```

`COUNT(*)` and `COUNT(column)` answer different questions. A NULL is not counted by `COUNT(column)`.

## 2.10 NULL in sorting and uniqueness

PostgreSQL supports explicit NULL ordering:

```sql
SELECT customer_name, credit_limit
FROM customers_demo
ORDER BY credit_limit ASC NULLS LAST;

SELECT customer_name, credit_limit
FROM customers_demo
ORDER BY credit_limit DESC NULLS FIRST;
```

For a normal PostgreSQL `UNIQUE` constraint, multiple NULLs are allowed by default because NULLs are treated as distinct for uniqueness checks. PostgreSQL also supports `UNIQUE NULLS NOT DISTINCT` when NULLs should compare as equal for that constraint.

## 2.11 IS DISTINCT FROM and IS NOT DISTINCT FROM

These PostgreSQL comparison predicates treat NULL as a comparable value and always return TRUE or FALSE, not UNKNOWN.

```sql
SELECT
    NULL IS DISTINCT FROM NULL AS same_missing_values,
    NULL IS DISTINCT FROM 10 AS different_values,
    NULL IS NOT DISTINCT FROM NULL AS not_distinct;
```

Useful when comparing nullable values:

```sql
SELECT *
FROM customers_demo
WHERE city IS DISTINCT FROM 'Ahmedabad';
```

This includes rows where `city` is NULL, unlike `city <> 'Ahmedabad'`.

## 2.12 Common NULL mistakes

| Mistake | Correct approach |
|---|---|
| `column = NULL` | `column IS NULL` |
| `column <> NULL` | `column IS NOT NULL` |
| Assuming NULL equals zero | Decide whether a fallback is justified; use `COALESCE` if so |
| Using `COUNT(column)` to count rows | Use `COUNT(*)` |
| Replacing all missing values with arbitrary defaults | Preserve unknowns unless a valid business rule defines a fallback |
| Using `NOT IN` when the list may contain NULL | Consider `NOT EXISTS` or clean the NULLs from the list |

### NOT IN and NULL warning

If a `NOT IN` list or subquery contains NULL, the result may become UNKNOWN for rows that otherwise appear not to match.

Potentially surprising:

```sql
SELECT 5 NOT IN (1, 2, NULL);
```

For anti-join logic, `NOT EXISTS` is often safer:

```sql
SELECT c.*
FROM customers_demo AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders_demo AS o
    WHERE o.customer_id = c.customer_id
);
```

---

# 3. Conditional Logic

## 3.1 What is conditional logic?

Conditional logic returns different values depending on whether conditions are satisfied. It is similar to `if / else if / else` logic in programming languages.

SQL's main conditional expression is `CASE`.

## 3.2 CASE expression

General syntax:

```sql
CASE
    WHEN condition_1 THEN result_1
    WHEN condition_2 THEN result_2
    ELSE default_result
END
```

PostgreSQL evaluates conditions in order and returns the result for the first condition that is TRUE. If no condition is TRUE, it returns the `ELSE` result. If `ELSE` is omitted, the result is NULL.

Example:

```sql
SELECT
    customer_name,
    credit_limit,
    CASE
        WHEN credit_limit >= 60000 THEN 'High limit'
        WHEN credit_limit >= 30000 THEN 'Medium limit'
        WHEN credit_limit IS NOT NULL THEN 'Low limit'
        ELSE 'Limit not assigned'
    END AS credit_category
FROM customers_demo;
```

## 3.3 Searched CASE

A **searched CASE** evaluates independent Boolean conditions. This is the most flexible form.

```sql
SELECT
    order_id,
    amount,
    CASE
        WHEN status = 'Cancelled' THEN 'Do not count as completed'
        WHEN amount >= 30000 THEN 'Large order'
        WHEN amount >= 10000 THEN 'Medium order'
        ELSE 'Small order'
    END AS order_category
FROM orders_demo;
```

The order of `WHEN` clauses matters. Put more specific or higher-threshold conditions before broader ones when necessary.

## 3.4 Simple CASE

A **simple CASE** compares one expression against several values.

```sql
SELECT
    order_id,
    status,
    CASE status
        WHEN 'Shipped' THEN 'Completed dispatch'
        WHEN 'Processing' THEN 'Being prepared'
        WHEN 'Cancelled' THEN 'Cancelled order'
        ELSE 'Other status'
    END AS status_description
FROM orders_demo;
```

Use simple CASE when checking one expression for equality against multiple possible values. Use searched CASE for ranges, multiple columns, or more complex conditions.

## 3.5 CASE in SELECT

Create categories without changing the stored data:

```sql
SELECT
    customer_name,
    CASE
        WHEN status = 'Active' THEN 'Currently active'
        WHEN status = 'Inactive' THEN 'Not active'
        ELSE 'Status unknown'
    END AS customer_status
FROM customers_demo;
```

## 3.6 CASE in ORDER BY

Custom sort order:

```sql
SELECT order_id, status, amount
FROM orders_demo
ORDER BY
    CASE status
        WHEN 'Processing' THEN 1
        WHEN 'Shipped' THEN 2
        WHEN 'Cancelled' THEN 3
        ELSE 4
    END,
    order_date DESC;
```

## 3.7 CASE in aggregate functions

Conditional counting:

```sql
SELECT
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN status = 'Shipped' THEN 1 END) AS shipped_orders,
    COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) AS cancelled_orders
FROM orders_demo;
```

Conditional sums:

```sql
SELECT
    SUM(CASE WHEN status = 'Shipped' THEN amount ELSE 0 END) AS shipped_revenue,
    SUM(CASE WHEN status = 'Cancelled' THEN amount ELSE 0 END) AS cancelled_value
FROM orders_demo;
```

In PostgreSQL, `FILTER` is often a cleaner alternative for conditional aggregates:

```sql
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE status = 'Shipped') AS shipped_orders,
    SUM(amount) FILTER (WHERE status = 'Shipped') AS shipped_revenue
FROM orders_demo;
```

## 3.8 CASE and NULL

A condition such as `column = NULL` is still incorrect inside CASE. Use `IS NULL`.

```sql
SELECT
    customer_name,
    CASE
        WHEN city IS NULL THEN 'Missing city'
        ELSE city
    END AS city_label
FROM customers_demo;
```

## 3.9 CASE returns one compatible data type

All result branches of a CASE expression must resolve to a common output type.

Correct:

```sql
SELECT CASE
    WHEN amount >= 10000 THEN 'Large'
    ELSE 'Small'
END AS order_size
FROM orders_demo;
```

Potential type conflict:

```sql
-- The branches are incompatible without a common type
-- SELECT CASE WHEN amount > 10000 THEN 'Large' ELSE 0 END FROM orders_demo;
```

Use consistent types or explicit casts.

## 3.10 GREATEST() and LEAST()

`GREATEST()` returns the largest of its arguments. `LEAST()` returns the smallest.

```sql
SELECT
    GREATEST(10, 25, 7, 18) AS largest_value,
    LEAST(10, 25, 7, 18) AS smallest_value;
```

Example: clamp a discount to an allowed range:

```sql
SELECT
    order_id,
    LEAST(GREATEST(COALESCE(discount, 0), 0), 20) AS capped_discount
FROM orders_demo;
```

PostgreSQL ignores NULL arguments in `GREATEST` and `LEAST`; the result is NULL only when all arguments are NULL. This differs from some other database systems, so check behaviour when moving SQL between DBMSs.

## 3.11 Conditional expressions and short-circuiting

`CASE` normally evaluates only the result expression needed for the selected branch. However, PostgreSQL may evaluate some constant expressions during planning, so do not rely on CASE as an absolute guard against every possible planning-time error. For ordinary row-dependent expressions, use clear conditions and safe functions such as `NULLIF` to prevent invalid operations.

Safe division pattern:

```sql
SELECT revenue / NULLIF(units, 0) AS revenue_per_unit
FROM sales_summary;
```

## 3.12 Practical business example: order classification

```sql
SELECT
    order_id,
    amount,
    status,
    CASE
        WHEN status = 'Cancelled' THEN 'Excluded'
        WHEN amount >= 40000 THEN 'Premium order'
        WHEN amount >= 15000 THEN 'Standard order'
        ELSE 'Small order'
    END AS reporting_category,
    CASE
        WHEN status = 'Shipped' THEN amount
        ELSE 0
    END AS recognised_shipped_amount
FROM orders_demo;
```

The thresholds and revenue-recognition rule are illustrative. A real business must define them explicitly.

---

# 4. String Functions

## 4.1 What is a string?

A string is text data, commonly stored in PostgreSQL using `TEXT`, `VARCHAR(n)`, or `CHAR(n)`.

- `TEXT` stores variable-length text without a declared length limit.
- `VARCHAR(n)` stores variable-length text with a maximum character length.
- `CHAR(n)` is fixed-length and blank-padded; it is rarely the best default for ordinary text.

PostgreSQL does not provide a meaningful performance advantage for `VARCHAR(n)` over `TEXT` in ordinary use. Choose a length limit when it represents a real data rule.

## 4.2 String concatenation

Use `||` to concatenate strings:

```sql
SELECT 'Hello' || ' ' || 'PostgreSQL' AS greeting;

SELECT customer_name || ' - ' || COALESCE(city, 'Unknown city') AS customer_label
FROM customers_demo;
```

`concat()` also concatenates values and treats NULL arguments as empty strings:

```sql
SELECT concat('SQL', ' ', 'Functions') AS result;
```

`concat_ws(separator, value1, value2, ...)` joins values using a separator and skips NULL values:

```sql
SELECT concat_ws(', ', customer_name, city, email) AS customer_details
FROM customers_demo;
```

Do not confuse these behaviours: `||` with a NULL input produces NULL, while `concat()` and `concat_ws()` handle NULL arguments differently.

## 4.3 UPPER() and LOWER()

Change letter case:

```sql
SELECT
    UPPER(customer_name) AS uppercase_name,
    LOWER(customer_name) AS lowercase_name
FROM customers_demo;
```

Useful for normalisation and case-insensitive comparisons, although PostgreSQL also provides `ILIKE` and other comparison options.

## 4.4 LENGTH() and character length

`LENGTH(text)` returns the number of characters in a text value (in the database encoding).

```sql
SELECT
    customer_name,
    LENGTH(customer_name) AS name_length
FROM customers_demo;
```

For a multibyte UTF-8 string, character count and byte count may differ. `OCTET_LENGTH(text)` returns the number of bytes.

```sql
SELECT
    LENGTH('café') AS character_count,
    OCTET_LENGTH('café') AS byte_count;
```

Exact byte count depends on the database encoding.

## 4.5 TRIM(), LTRIM(), and RTRIM()

Remove unwanted characters from text boundaries.

```sql
SELECT
    TRIM('   PostgreSQL   ') AS trimmed,
    LTRIM('   PostgreSQL') AS left_trimmed,
    RTRIM('PostgreSQL   ') AS right_trimmed;
```

Remove a specified set of characters:

```sql
SELECT TRIM(BOTH '_' FROM '__SQL__') AS result;
```

`TRIM` removes characters from the ends, not from the middle of a string.

## 4.6 SUBSTRING()

Extract part of a string.

```sql
SELECT SUBSTRING('PostgreSQL' FROM 1 FOR 4) AS result;
```

PostgreSQL also supports the comma-style form:

```sql
SELECT SUBSTRING('PostgreSQL', 1, 4) AS result;
```

Positions are one-based. A negative or out-of-range position should be tested against the exact use case rather than assumed to behave like a programming language's slice operation.

## 4.7 LEFT() and RIGHT()

Return characters from the left or right end:

```sql
SELECT
    LEFT('PostgreSQL', 4) AS first_four,
    RIGHT('PostgreSQL', 3) AS last_three;
```

## 4.8 REPLACE()

Replace all occurrences of a substring:

```sql
SELECT REPLACE('2026/12/23', '/', '-') AS formatted_date_text;
```

Example:

```sql
SELECT
    customer_name,
    REPLACE(customer_name, ' ', '_') AS underscored_name
FROM customers_demo;
```

`REPLACE` performs literal substring replacement, not regular-expression replacement.

## 4.9 POSITION() and STRPOS()

Find the position of a substring:

```sql
SELECT
    POSITION('@' IN 'student@example.com') AS at_position,
    STRPOS('student@example.com', '@') AS at_position_2;
```

Both return zero when the substring is not found. Positions are one-based when found.

## 4.10 SPLIT_PART()

Extract a field separated by a delimiter:

```sql
SELECT
    SPLIT_PART('student@example.com', '@', 1) AS username,
    SPLIT_PART('student@example.com', '@', 2) AS domain;
```

Example using a stored email:

```sql
SELECT
    email,
    SPLIT_PART(email, '@', 2) AS email_domain
FROM customers_demo
WHERE email IS NOT NULL;
```

`SPLIT_PART` is convenient for simple delimiters. It is not a complete parser for quoted CSV, nested data, or arbitrary email syntax.

## 4.11 REVERSE()

Reverse a string:

```sql
SELECT REVERSE('DATABASE') AS reversed_text;
```

## 4.12 LPAD() and RPAD()

Pad a string to a requested length:

```sql
SELECT
    LPAD('42', 5, '0') AS left_padded,
    RPAD('SQL', 6, '.') AS right_padded;
```

Useful for display formatting, but do not convert numeric identifiers into padded text unless the formatting is genuinely required.

## 4.13 INITCAP()

Capitalise the first letter of each word according to PostgreSQL's rules:

```sql
SELECT INITCAP('modern sql learning') AS title_case;
```

This is not a universal human-name formatter. Names have cultural and linguistic conventions that simple title casing may damage.

## 4.14 FORMAT()

PostgreSQL's `FORMAT()` creates formatted text using placeholders:

```sql
SELECT FORMAT('Customer: %s | ID: %s', customer_name, customer_id)
FROM customers_demo;
```

Common placeholders include `%s` for string-style output, `%I` for SQL identifiers, and `%L` for SQL literals. `%I` and `%L` are especially useful in carefully written dynamic SQL inside server-side code. Do not use string concatenation with untrusted input to build executable SQL.

## 4.15 LIKE and ILIKE

Pattern matching with wildcards:

- `%` matches zero or more characters.
- `_` matches exactly one character.

```sql
-- Names beginning with A
SELECT * FROM customers_demo
WHERE customer_name LIKE 'A%';

-- Names containing 'ar'
SELECT * FROM customers_demo
WHERE customer_name ILIKE '%ar%';
```

`LIKE` is case-sensitive according to the applicable collation; PostgreSQL's `ILIKE` performs case-insensitive pattern matching for the locale/collation context.

Examples:

```sql
-- Exactly one character before 'ara'
SELECT * FROM customers_demo
WHERE customer_name LIKE '_ara%';

-- Email addresses ending in example.com
SELECT * FROM customers_demo
WHERE email ILIKE '%@example.com';
```

A leading wildcard such as `'%text'` often prevents an ordinary B-tree index from being used efficiently for the pattern. For large text-search workloads, investigate suitable indexes and PostgreSQL text-search or trigram features.

## 4.16 Regular-expression matching

PostgreSQL provides regular-expression operators:

- `~` — matches, case-sensitive.
- `~*` — matches, case-insensitive.
- `!~` — does not match, case-sensitive.
- `!~*` — does not match, case-insensitive.

```sql
-- A simple illustrative email-shape check, not full email validation
SELECT *
FROM customers_demo
WHERE email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$';
```

Regular expressions are powerful, but complex patterns can become difficult to maintain. A pattern that checks a basic shape does not prove that an email address exists or can receive mail.

## 4.17 REGEXP_REPLACE() and REGEXP_MATCHES()

Replace text using a regular expression:

```sql
SELECT REGEXP_REPLACE('Phone: +91 98765-43210', '[^0-9]', '', 'g') AS digits_only;
```

The `g` flag means global replacement (replace all matches).

Extract matches:

```sql
SELECT REGEXP_MATCHES('Order ID: 5821', '[0-9]+');
```

`REGEXP_MATCHES` returns a set of text arrays, so its output shape is different from a simple scalar string function.

## 4.18 STRING_AGG()

`STRING_AGG()` is an aggregate function that combines text values from multiple rows into one string.

```sql
SELECT
    city,
    STRING_AGG(customer_name, ', ' ORDER BY customer_name) AS customers
FROM customers_demo
WHERE city IS NOT NULL
GROUP BY city;
```

It is useful for grouped reports. Use an explicit `ORDER BY` inside the aggregate when the output order matters.

## 4.19 Common string-function mistakes

- Forgetting that string positions are generally one-based.
- Using `||` when an input may be NULL without handling it.
- Assuming `TRIM` removes spaces in the middle of text.
- Using `LIKE` when a regular expression is required, or using a regex for a simple literal match.
- Assuming `LENGTH` means bytes; use `OCTET_LENGTH` for byte count.
- Treating formatted output as a substitute for correct data types.
- Building dynamic SQL by concatenating untrusted user input.

---

# 5. Numeric Functions

## 5.1 Numeric data types recap

PostgreSQL numeric types include:

| Type | Purpose |
|---|---|
| `SMALLINT` | Small-range integer |
| `INTEGER` / `INT` | Common integer |
| `BIGINT` | Large-range integer |
| `NUMERIC(p, s)` / `DECIMAL(p, s)` | Exact decimal arithmetic with defined precision and scale |
| `REAL` | Approximate floating-point value |
| `DOUBLE PRECISION` | Approximate higher-precision floating-point value |

For money-like values and exact decimal business calculations, `NUMERIC` is often preferable to binary floating-point types. Choose precision and scale based on the domain and required range.

## 5.2 Basic arithmetic operators

| Operator | Meaning | Example |
|---|---|---|
| `+` | Addition | `price + tax` |
| `-` | Subtraction | `revenue - cost` |
| `*` | Multiplication | `price * quantity` |
| `/` | Division | `revenue / units` |
| `%` | Modulo / remainder | `17 % 5` |
| `^` | Exponentiation | `2 ^ 3` |

```sql
SELECT
    10 + 5 AS addition,
    10 - 5 AS subtraction,
    10 * 5 AS multiplication,
    10::NUMERIC / 4 AS division,
    17 % 5 AS remainder,
    2 ^ 3 AS power;
```

PostgreSQL integer division truncates the fractional part:

```sql
SELECT 5 / 2 AS integer_division;
```

Use a numeric operand when a decimal result is required:

```sql
SELECT 5::NUMERIC / 2 AS decimal_division;
```

## 5.3 ABS()

Returns the absolute value:

```sql
SELECT ABS(-25) AS positive_value;
```

Example: absolute variance between expected and actual amounts:

```sql
SELECT ABS(actual_amount - expected_amount) AS absolute_variance
FROM financial_results;
```

## 5.4 ROUND()

Rounds a number to a specified number of decimal places.

```sql
SELECT
    ROUND(18.5678::NUMERIC, 2) AS two_decimal_places,
    ROUND(18.5678::NUMERIC) AS nearest_integer;
```

For PostgreSQL `NUMERIC`, ties are rounded away from zero. Floating-point rounding can behave differently because the stored value is approximate.

## 5.5 CEIL() / CEILING() and FLOOR()

- `CEIL()` or `CEILING()` rounds upward to the next integer.
- `FLOOR()` rounds downward to the previous integer.

```sql
SELECT
    CEIL(4.2) AS rounded_up,
    FLOOR(4.8) AS rounded_down;
```

For negative values, remember that floor means toward negative infinity, not simply removing the decimal part.

## 5.6 TRUNC()

Truncates a number to a specified number of decimal places without rounding:

```sql
SELECT
    ROUND(12.987, 2) AS rounded_result,
    TRUNC(12.987, 2) AS truncated_result;
```

The two operations are not interchangeable.

## 5.7 MOD() and modulo

`MOD(a, b)` returns the remainder after division:

```sql
SELECT MOD(17, 5) AS remainder;
```

The `%` operator provides the same basic remainder operation for numeric values.

## 5.8 POWER() and SQRT()

```sql
SELECT
    POWER(5, 2) AS five_squared,
    SQRT(144) AS square_root;
```

The `^` operator is also available for exponentiation in PostgreSQL. `POWER()` can make the intent clearer in some queries.

## 5.9 SIGN()

Returns `-1`, `0`, or `1` depending on whether the input is negative, zero, or positive.

```sql
SELECT
    SIGN(-12) AS negative_sign,
    SIGN(0) AS zero_sign,
    SIGN(12) AS positive_sign;
```

## 5.10 GREATEST() and LEAST() for numeric values

```sql
SELECT
    GREATEST(10, 20, 5) AS maximum_value,
    LEAST(10, 20, 5) AS minimum_value;
```

These functions can compare multiple expressions. See the NULL behaviour described earlier in the conditional-logic section.

## 5.11 Random numbers

`RANDOM()` returns a pseudo-random floating-point value from 0 inclusive to 1 exclusive.

```sql
SELECT RANDOM() AS random_fraction;

SELECT FLOOR(RANDOM() * 100 + 1)::INTEGER AS random_integer_1_to_100;
```

Random values are useful for demonstrations and sampling, not for security-sensitive tokens, passwords, or cryptographic keys. Use cryptographically secure facilities for security requirements.

## 5.12 PI() and mathematical functions

```sql
SELECT PI() AS pi_value;
```

PostgreSQL also provides functions such as `EXP`, `LN`, `LOG`, trigonometric functions, and degree/radian conversions. Check the PostgreSQL function reference for exact argument and return types when using less common functions.

## 5.13 Division by zero

Division by zero raises an error for numeric division. Protect the denominator:

```sql
SELECT
    revenue / NULLIF(units_sold, 0) AS revenue_per_unit
FROM sales_summary;
```

If a report should display zero rather than NULL when the denominator is zero, make that policy explicit:

```sql
SELECT
    COALESCE(revenue / NULLIF(units_sold, 0), 0) AS revenue_per_unit_display
FROM sales_summary;
```

This is a reporting choice, not a mathematical equivalence. Zero may incorrectly imply that a valid rate was measured.

## 5.14 Type casting and numeric precision

Use `CAST(value AS type)` or PostgreSQL's `value::type` syntax.

```sql
SELECT
    CAST(5 AS NUMERIC) / 2 AS standard_cast,
    5::NUMERIC / 2 AS postgres_cast;
```

Avoid relying on implicit casts in complex calculations. Make the intended precision clear.

## 5.15 Percentage calculations

A common percentage formula is:

```text
percentage = (part / total) * 100
```

SQL example:

```sql
SELECT
    revenue,
    total_revenue,
    revenue / NULLIF(total_revenue, 0) * 100 AS revenue_percentage
FROM regional_revenue;
```

For exact decimal reporting, ensure at least one operand is `NUMERIC` and choose an appropriate rounding point.

## 5.16 Discount and tax calculations

```sql
SELECT
    order_id,
    amount,
    COALESCE(discount, 0) AS discount_percent,
    ROUND(
        amount * (1 - COALESCE(discount, 0) / 100.0),
        2
    ) AS discounted_amount
FROM orders_demo;
```

Add a tax rate after the discount only if that is the applicable business rule:

```sql
SELECT
    amount,
    ROUND(amount * (1 - COALESCE(discount, 0) / 100.0), 2) AS after_discount,
    ROUND(
        amount * (1 - COALESCE(discount, 0) / 100.0) * 1.18,
        2
    ) AS after_discount_and_illustrative_tax
FROM orders_demo;
```

The tax rate and order of calculation are illustrative; real tax treatment depends on the applicable rules and the meaning of the stored amount.

## 5.17 Common numeric mistakes

- Accidentally performing integer division.
- Dividing by zero.
- Using floating-point types for exact financial values without understanding approximation.
- Rounding too early and accumulating rounding error.
- Confusing `ROUND` with `TRUNC`.
- Treating a missing value as zero without a business justification.
- Forgetting that `NULL` propagates through ordinary arithmetic.

---

# 6. Date and Time Functions

## 6.1 Why date and time data matters

Date/time values are essential for:

- Order and payment timelines.
- Customer age and tenure calculations.
- Daily, weekly, and monthly reporting.
- Delivery and processing duration.
- Subscription and renewal tracking.
- Time-based filtering and trend analysis.

Store temporal values using appropriate date/time data types rather than text whenever possible.

## 6.2 PostgreSQL date/time data types

| Type | Meaning | Example |
|---|---|---|
| `DATE` | Calendar date, no time | `DATE '2026-12-23'` |
| `TIME` | Time of day, no date | `TIME '14:30:00'` |
| `TIMESTAMP` | Date and time without time zone | `TIMESTAMP '2026-12-23 14:30:00'` |
| `TIMESTAMPTZ` | Timestamp with time-zone-aware instant semantics | `TIMESTAMPTZ '2026-12-23 14:30:00+05:30'` |
| `INTERVAL` | Duration or calendar interval | `INTERVAL '2 days'` |

PostgreSQL's `TIMESTAMP` means `timestamp without time zone`. `TIMESTAMPTZ` is an abbreviation for `timestamp with time zone`.

## 6.3 DATE literals

Use typed literals to make the intended data type clear:

```sql
SELECT DATE '2026-12-23' AS example_date;
```

Date format in typed ISO literals is `YYYY-MM-DD`.

## 6.4 TIME and TIMESTAMP literals

```sql
SELECT
    TIME '14:30:00' AS example_time,
    TIMESTAMP '2026-12-23 14:30:00' AS example_timestamp,
    TIMESTAMPTZ '2026-12-23 14:30:00+05:30' AS example_timestamptz;
```

A `TIMESTAMP` has no time-zone information. A `TIMESTAMPTZ` represents an instant; PostgreSQL converts input to its internal representation and displays it using the session time zone.

## 6.5 CURRENT_DATE, CURRENT_TIME, and CURRENT_TIMESTAMP

```sql
SELECT
    CURRENT_DATE AS today,
    CURRENT_TIME AS current_time,
    CURRENT_TIMESTAMP AS current_timestamp;
```

Related functions:

- `CURRENT_DATE` returns the current date.
- `CURRENT_TIME` returns the current time with time zone.
- `CURRENT_TIMESTAMP` returns the current transaction's start timestamp.
- `LOCALTIME` returns local time without time zone.
- `LOCALTIMESTAMP` returns local timestamp without time zone.

In PostgreSQL, `CURRENT_TIMESTAMP`, `now()`, and `transaction_timestamp()` are stable for the duration of the current transaction. `statement_timestamp()` gives the start time of the current statement. `clock_timestamp()` returns the actual current clock time and can change within a statement.

```sql
SELECT
    NOW() AS transaction_time,
    STATEMENT_TIMESTAMP() AS statement_time,
    CLOCK_TIMESTAMP() AS wall_clock_time;
```

This distinction matters in long transactions and time-sensitive logging.

## 6.6 Extracting parts with EXTRACT()

`EXTRACT(field FROM source)` retrieves a component from a date/time value.

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
    EXTRACT(MONTH FROM order_date) AS order_month,
    EXTRACT(DAY FROM order_date) AS order_day,
    EXTRACT(HOUR FROM order_date) AS order_hour
FROM orders_demo;
```

Common fields include:

- `YEAR`, `MONTH`, `DAY`
- `HOUR`, `MINUTE`, `SECOND`
- `DOW` — day of week, Sunday = 0 through Saturday = 6.
- `ISODOW` — ISO day of week, Monday = 1 through Sunday = 7.
- `DOY` — day of year.
- `WEEK` — ISO week number.
- `QUARTER` — quarter of year.
- `EPOCH` — seconds since the Unix epoch for applicable date/time values.

Example:

```sql
SELECT
    order_date,
    EXTRACT(ISODOW FROM order_date) AS iso_weekday,
    EXTRACT(QUARTER FROM order_date) AS order_quarter
FROM orders_demo;
```

`EXTRACT` returns a numeric value. Cast it if an integer is required for a particular application.

## 6.7 DATE_PART()

`DATE_PART()` is an alternative function form for extracting a field:

```sql
SELECT DATE_PART('year', order_date) AS order_year
FROM orders_demo;
```

`EXTRACT` is standard SQL-style syntax and is often easier to read.

## 6.8 DATE_TRUNC()

`DATE_TRUNC()` truncates a timestamp to a chosen boundary, such as the start of a year, month, week, or day.

```sql
SELECT
    DATE_TRUNC('year', order_date) AS year_start,
    DATE_TRUNC('month', order_date) AS month_start,
    DATE_TRUNC('week', order_date) AS week_start,
    DATE_TRUNC('day', order_date) AS day_start
FROM orders_demo;
```

For timestamps, `DATE_TRUNC('month', ...)` returns a timestamp at the beginning of that month. For `TIMESTAMPTZ`, the time-zone context affects the truncation boundary; PostgreSQL supports a time-zone argument in the relevant `date_trunc` signature.

Monthly revenue grouping:

```sql
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(amount) AS total_order_amount
FROM orders_demo
WHERE status = 'Shipped'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

## 6.9 Date arithmetic

Add or subtract an integer number of days from a date:

```sql
SELECT
    DATE '2026-12-23' + 7 AS one_week_later,
    DATE '2026-12-23' - 7 AS one_week_earlier;
```

Add an interval to a timestamp:

```sql
SELECT
    TIMESTAMP '2026-12-23 10:00:00' + INTERVAL '3 hours' AS later_time,
    TIMESTAMP '2026-12-23 10:00:00' + INTERVAL '2 days' AS two_days_later;
```

Subtract two dates to get an integer number of days:

```sql
SELECT DATE '2026-12-23' - DATE '2026-12-01' AS day_difference;
```

Subtract timestamps to get an interval:

```sql
SELECT
    TIMESTAMP '2026-12-23 15:00:00'
    - TIMESTAMP '2026-12-23 10:30:00' AS elapsed_interval;
```

## 6.10 INTERVAL values

Intervals represent durations or calendar components.

```sql
SELECT
    INTERVAL '5 days' AS five_days,
    INTERVAL '2 hours 30 minutes' AS two_and_half_hours,
    INTERVAL '1 year 2 months' AS fourteen_calendar_months;
```

Intervals can be added to date/time values:

```sql
SELECT CURRENT_DATE + INTERVAL '30 days' AS date_after_thirty_days;
```

Calendar months are not fixed numbers of days. Adding one month to a date near the end of a month can produce a date adjusted to the last valid day of the target month. Do not assume every month is 30 days.

## 6.11 AGE()

`AGE()` calculates a symbolic interval between dates or timestamps.

```sql
SELECT AGE(DATE '2026-12-23', DATE '2003-05-14') AS age_interval;
```

With one argument, it compares the value with the current date/time context:

```sql
SELECT AGE(CURRENT_DATE, DATE '2003-05-14') AS age_interval;
```

`AGE()` returns years, months, and days as an interval. It is useful for calendar-style age/tenure calculations, but for exact elapsed duration use timestamp subtraction and define the units precisely.

## 6.12 TO_CHAR() for formatting

`TO_CHAR()` converts date/time or numeric values into formatted text.

```sql
SELECT
    TO_CHAR(order_date, 'DD-MM-YYYY HH24:MI') AS formatted_order_time
FROM orders_demo;
```

Common date/time format patterns:

| Pattern | Meaning |
|---|---|
| `YYYY` | Four-digit year |
| `YY` | Two-digit year |
| `MM` | Month number |
| `Mon` | Abbreviated month name |
| `Month` | Full month name, padded to fixed width unless fill mode is used |
| `DD` | Day of month |
| `Dy` | Abbreviated weekday |
| `Day` | Full weekday, padded unless fill mode is used |
| `HH24` | Hour from 00 to 23 |
| `HH12` | Hour from 01 to 12 |
| `MI` | Minute |
| `SS` | Second |
| `AM` / `PM` | Meridiem indicator |

Examples:

```sql
SELECT
    TO_CHAR(CURRENT_DATE, 'FMDay, DD FMMonth YYYY') AS readable_date,
    TO_CHAR(CURRENT_TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS timestamp_text;
```

`TO_CHAR` returns text. Keep values as date/time types for filtering, joining, and date arithmetic; format them only for display or export.

## 6.13 TO_DATE() and TO_TIMESTAMP()

Convert text to date/time using a format pattern:

```sql
SELECT TO_DATE('23-12-2026', 'DD-MM-YYYY') AS parsed_date;

SELECT TO_TIMESTAMP(
    '23-12-2026 14:30:00',
    'DD-MM-YYYY HH24:MI:SS'
) AS parsed_timestamp;
```

Prefer typed literals or parameterised input when possible. Parsing arbitrary user-entered text requires validation; a format mask alone does not guarantee the input represents a valid business value.

## 6.14 EXTRACT vs DATE_TRUNC vs TO_CHAR

| Function | Main purpose | Result type / idea |
|---|---|---|
| `EXTRACT` | Get one component, e.g. year or month | Numeric component |
| `DATE_TRUNC` | Move a date/time value to a period boundary | Date/time value |
| `TO_CHAR` | Format a date/time as display text | Text |

Use `DATE_TRUNC` for time-based grouping, `EXTRACT` for component analysis, and `TO_CHAR` for presentation.

## 6.15 Time zones and TIMESTAMPTZ

Time zones are essential when users, services, or transactions operate in multiple regions.

Key concepts:

- `TIMESTAMP WITHOUT TIME ZONE` stores a calendar date/time without identifying a global instant.
- `TIMESTAMP WITH TIME ZONE` (`TIMESTAMPTZ`) represents an instant and is displayed in the current session time zone.
- PostgreSQL does not preserve the originally supplied time-zone label/offset as part of the `TIMESTAMPTZ` value.
- Use IANA time-zone names such as `Asia/Kolkata` when applying regional time-zone rules.

Inspect the session time zone:

```sql
SHOW TIME ZONE;
```

Set it for the current session:

```sql
SET TIME ZONE 'Asia/Kolkata';
```

Convert a `TIMESTAMPTZ` to a chosen local wall-clock representation using `AT TIME ZONE`:

```sql
SELECT
    CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Kolkata' AS kolkata_local_time;
```

`AT TIME ZONE` behaviour depends on whether its input is `timestamp without time zone` or `timestamp with time zone`. Understand the input type before using it.

## 6.16 Filtering by date ranges

For a timestamp column, a half-open range is usually a robust pattern:

```sql
SELECT *
FROM orders_demo
WHERE order_date >= TIMESTAMP '2026-03-01 00:00:00'
  AND order_date <  TIMESTAMP '2026-04-01 00:00:00';
```

This includes all times in March without guessing the final fractional second of the last day.

Avoid applying a function to the filtered column when a simple range can express the condition:

```sql
-- Often less index-friendly
WHERE DATE_TRUNC('day', order_date) = TIMESTAMP '2026-03-10 00:00:00'

-- Usually preferable for a normal index on order_date
WHERE order_date >= TIMESTAMP '2026-03-10 00:00:00'
  AND order_date <  TIMESTAMP '2026-03-11 00:00:00'
```

The planner and available indexes determine actual performance; verify important queries with `EXPLAIN (ANALYZE, BUFFERS)`.

## 6.17 Date/time business examples

### Orders placed in a particular year

```sql
SELECT *
FROM orders_demo
WHERE order_date >= TIMESTAMP '2026-01-01 00:00:00'
  AND order_date <  TIMESTAMP '2027-01-01 00:00:00';
```

### Monthly order totals

```sql
SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    COUNT(*) AS order_count,
    SUM(amount) AS total_amount
FROM orders_demo
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;
```

### Delivery duration

```sql
SELECT
    order_id,
    shipped_at - order_date AS delivery_interval
FROM orders_demo
WHERE shipped_at IS NOT NULL;
```

### Orders not yet shipped

```sql
SELECT *
FROM orders_demo
WHERE shipped_at IS NULL
  AND status <> 'Cancelled';
```

This condition excludes rows with NULL status too, because `NULL <> 'Cancelled'` is UNKNOWN. If NULL status should also be included, add `OR status IS NULL`.

### Days since order

```sql
SELECT
    order_id,
    CURRENT_DATE - order_date::DATE AS days_since_order
FROM orders_demo;
```

This calculates calendar-date difference, not exact elapsed 24-hour periods.

## 6.18 Common date/time mistakes

- Storing dates as text and then relying on text sorting.
- Confusing `TIMESTAMP` with `TIMESTAMPTZ`.
- Assuming a timestamp without time zone identifies a unique global instant.
- Formatting a timestamp to text before filtering or grouping when a date/time expression is more appropriate.
- Using `BETWEEN` with an end date at midnight and accidentally excluding most of the final day.
- Assuming a month is always 30 days.
- Confusing calendar age (`AGE`) with exact elapsed duration.
- Forgetting that `CURRENT_TIMESTAMP` is fixed at transaction start in PostgreSQL.
- Ignoring session time-zone settings.

---

# 7. Combining Functions and Expressions

Real queries often combine several function families. The following examples show how to build readable expressions from smaller pieces.

## 7.1 Clean text and provide a fallback

```sql
SELECT
    customer_id,
    customer_name,
    COALESCE(NULLIF(TRIM(city), ''), 'City unavailable') AS cleaned_city
FROM customers_demo;
```

## 7.2 Build a customer display label

```sql
SELECT
    CONCAT_WS(
        ' | ',
        customer_name,
        COALESCE(city, 'Unknown city'),
        COALESCE(email, 'No email')
    ) AS customer_label
FROM customers_demo;
```

## 7.3 Calculate a safe discounted amount

```sql
SELECT
    order_id,
    ROUND(
        amount * (1 - COALESCE(discount, 0)::NUMERIC / 100),
        2
    ) AS discounted_amount
FROM orders_demo;
```

## 7.4 Create a reporting category

```sql
SELECT
    order_id,
    CASE
        WHEN status = 'Cancelled' THEN 'Cancelled'
        WHEN amount >= 30000 THEN 'High value'
        WHEN amount >= 10000 THEN 'Medium value'
        ELSE 'Low value'
    END AS order_category
FROM orders_demo;
```

## 7.5 Build a monthly report

```sql
SELECT
    DATE_TRUNC('month', order_date) AS month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE status = 'Shipped') AS shipped_orders,
    ROUND(SUM(amount) FILTER (WHERE status = 'Shipped'), 2) AS shipped_amount,
    ROUND(AVG(amount), 2) AS average_order_amount
FROM orders_demo
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

## 7.6 Calculate shipping time in hours

```sql
SELECT
    order_id,
    ROUND(
        EXTRACT(EPOCH FROM (shipped_at - order_date)) / 3600.0,
        2
    ) AS shipping_hours
FROM orders_demo
WHERE shipped_at IS NOT NULL;
```

`EXTRACT(EPOCH FROM interval)` returns the interval length in seconds. Divide by 3600 to convert seconds to hours.

---

# 8. Function and Expression Evaluation: Important Concepts

## 8.1 Data types and implicit conversion

Functions have expected input types and return types. PostgreSQL may implicitly convert compatible values, but ambiguous or incompatible expressions can fail.

Prefer explicit casts when the intended type is important:

```sql
SELECT '2026-12-23'::DATE;
SELECT CAST('123.45' AS NUMERIC(8, 2));
```

Do not rely on locale-dependent text representations for dates or numbers in application data exchange.

## 8.2 NULL propagation

Many expressions return NULL when one of their required inputs is NULL:

```sql
SELECT 100 + NULL AS result;
SELECT UPPER(NULL::TEXT) AS result;
```

Some functions, including `COALESCE`, `CONCAT`, and `CONCAT_WS`, have specific NULL-handling rules. Learn the behaviour of each function rather than assuming all functions propagate NULL in the same way.

## 8.3 Function volatility in PostgreSQL

PostgreSQL classifies functions by volatility:

- `IMMUTABLE` — same result for the same arguments forever; does not depend on database state or current time.
- `STABLE` — same result for the same arguments within one statement; may depend on settings or database state in controlled ways.
- `VOLATILE` — may change even within a statement or have side effects.

Examples include immutable arithmetic/string transformations, stable current-transaction time functions, and volatile random/clock functions. This classification matters when defining custom functions, expression indexes, and generated expressions.

## 8.4 Formatting versus storing

A formatted number or date is text. Do not replace typed values with formatted strings in the database merely to make a report look attractive.

Good approach:

- Store amounts as numeric types.
- Store dates/timestamps as temporal types.
- Format at the presentation/reporting boundary.

## 8.5 Performance and indexes

Functions applied to a column in a filter can affect index usage. For example:

```sql
WHERE LOWER(email) = 'aarav@example.com'
```

A normal index on `email` may not directly support this expression. Options include storing normalised values, using an appropriate case-insensitive type/collation, or creating an expression index:

```sql
CREATE INDEX IF NOT EXISTS idx_customers_demo_lower_email
ON customers_demo (LOWER(email));
```

Only create indexes when a real workload justifies them. Indexes consume storage and add write overhead.

---

# 9. Common Interview and Exam Comparisons

## 9.1 NULL vs zero vs empty string

| Value | Meaning |
|---|---|
| `NULL` | Unknown, missing, or not applicable |
| `0` | Known numeric zero |
| `''` | Known empty text value |
| `'NULL'` | Four ordinary text characters |

## 9.2 COALESCE vs NULLIF

| COALESCE | NULLIF |
|---|---|
| Returns the first non-NULL argument | Returns NULL if two arguments are equal |
| Often used for fallback values | Often used to convert a special value into NULL |
| Can accept multiple arguments | Takes two arguments |
| Example: `COALESCE(city, 'Unknown')` | Example: `NULLIF(quantity, 0)` |

## 9.3 Searched CASE vs simple CASE

| Searched CASE | Simple CASE |
|---|---|
| Tests Boolean conditions | Compares one expression with values |
| Supports ranges and compound conditions | Best for equality-based alternatives |
| `CASE WHEN amount > 100 THEN ...` | `CASE status WHEN 'Paid' THEN ...` |

## 9.4 ROUND vs TRUNC

| ROUND | TRUNC |
|---|---|
| Rounds to requested precision | Removes digits beyond requested precision |
| May change the retained final digit | Does not round the retained digit |

## 9.5 LIKE vs ILIKE vs regular expressions

| Feature | Purpose |
|---|---|
| `LIKE` | Wildcard pattern matching, case-sensitive in ordinary use |
| `ILIKE` | PostgreSQL case-insensitive LIKE-style matching |
| `~` / `~*` | Regular-expression matching |

## 9.6 EXTRACT vs DATE_TRUNC vs TO_CHAR

| EXTRACT | DATE_TRUNC | TO_CHAR |
|---|---|---|
| Retrieves a component | Returns a period boundary | Returns formatted text |
| Useful for component analysis | Useful for time grouping | Useful for display/export |

## 9.7 TIMESTAMP vs TIMESTAMPTZ

| TIMESTAMP | TIMESTAMPTZ |
|---|---|
| Date and time without time-zone semantics | Represents an instant, displayed in session time zone |
| Does not identify a unique global moment by itself | Input offsets/time zones are converted to the internal instant |
| Useful for local wall-clock values when that is the intended meaning | Usually preferable for events that occur at a real instant across time zones |

---

# 10. Practice Exercises

Use the demo tables from Section 1 or create your own tables with equivalent columns. Try each question before reading the solutions.

## 10.1 NULL and COALESCE exercises

1. Display every customer and replace a missing city with `City not available`.
2. Find customers whose email is NULL.
3. Find customers whose credit limit is present.
4. Display missing credit limits as zero, without updating the table.
5. Calculate each order's amount after discount, treating a missing discount as zero.
6. Use `NULLIF` to avoid division by zero in a units/revenue calculation.
7. Explain why `email = NULL` does not find missing emails.
8. Count all customers and count only customers with an email.

## 10.2 Conditional logic exercises

9. Categorise credit limits as High (60,000 or more), Medium (30,000–59,999.99), Low (below 30,000), or Not assigned.
10. Convert order statuses into readable descriptions using simple CASE.
11. Categorise orders by amount using searched CASE.
12. Sort orders in the custom status order Processing, Shipped, Cancelled.
13. Count shipped and cancelled orders using conditional aggregation.
14. Use `FILTER` to calculate shipped revenue and average shipped amount.

## 10.3 String exercises

15. Display customer names in uppercase and lowercase.
16. Display the character length of each customer name.
17. Remove leading/trailing spaces from a text value.
18. Extract the username and domain from each non-NULL email.
19. Replace spaces in customer names with underscores.
20. Find customers whose names begin with `S`, ignoring case.
21. Display the first three and last three characters of each customer name.
22. Group customers by city and combine their names using `STRING_AGG`.

## 10.4 Numeric exercises

23. Calculate the discounted amount for every order and round it to two decimal places.
24. Show the absolute difference between two numeric values.
25. Demonstrate the difference between integer division and numeric division.
26. Use `CEIL`, `FLOOR`, and `TRUNC` on a positive decimal and a negative decimal.
27. Calculate a percentage while protecting against a zero denominator.
28. Generate a random integer from 1 to 100.

## 10.5 Date/time exercises

29. Display the current date and current timestamp.
30. Extract year, month, day, and weekday from each order timestamp.
31. Group orders by month and calculate total order amount.
32. Find orders placed during March 2026 using a half-open timestamp range.
33. Calculate the time between order placement and shipment for shipped orders.
34. Calculate the number of calendar days since each order date.
35. Format each order timestamp as `DD-MM-YYYY HH24:MI`.
36. Explain the difference between `TIMESTAMP` and `TIMESTAMPTZ`.

---

# 11. Practice Exercise Solutions

## 11.1 NULL and COALESCE solutions

**1. Replace missing city in output**

```sql
SELECT customer_name, COALESCE(city, 'City not available') AS city
FROM customers_demo;
```

**2. Customers with missing email**

```sql
SELECT *
FROM customers_demo
WHERE email IS NULL;
```

**3. Customers with a credit limit**

```sql
SELECT *
FROM customers_demo
WHERE credit_limit IS NOT NULL;
```

**4. Display missing limits as zero**

```sql
SELECT customer_name, COALESCE(credit_limit, 0) AS displayed_limit
FROM customers_demo;
```

**5. Amount after discount**

```sql
SELECT
    order_id,
    ROUND(amount * (1 - COALESCE(discount, 0) / 100.0), 2) AS net_amount
FROM orders_demo;
```

**6. Safe division**

```sql
SELECT revenue / NULLIF(units_sold, 0) AS revenue_per_unit
FROM sales_summary;
```

**7. Why `= NULL` fails**

Comparisons involving NULL produce UNKNOWN. `WHERE` retains only TRUE rows. Use `IS NULL` instead.

**8. Count customers and customers with email**

```sql
SELECT
    COUNT(*) AS all_customers,
    COUNT(email) AS customers_with_email
FROM customers_demo;
```

## 11.2 Conditional logic solutions

**9. Credit-limit categories**

```sql
SELECT
    customer_name,
    CASE
        WHEN credit_limit IS NULL THEN 'Not assigned'
        WHEN credit_limit >= 60000 THEN 'High'
        WHEN credit_limit >= 30000 THEN 'Medium'
        ELSE 'Low'
    END AS credit_category
FROM customers_demo;
```

**10. Status descriptions**

```sql
SELECT
    order_id,
    CASE status
        WHEN 'Shipped' THEN 'Dispatched to customer'
        WHEN 'Processing' THEN 'Being prepared'
        WHEN 'Cancelled' THEN 'Order cancelled'
        ELSE 'Unknown status'
    END AS status_description
FROM orders_demo;
```

**11. Order amount categories**

```sql
SELECT
    order_id,
    CASE
        WHEN amount >= 30000 THEN 'High'
        WHEN amount >= 10000 THEN 'Medium'
        ELSE 'Low'
    END AS amount_category
FROM orders_demo;
```

**12. Custom status ordering**

```sql
SELECT *
FROM orders_demo
ORDER BY CASE status
    WHEN 'Processing' THEN 1
    WHEN 'Shipped' THEN 2
    WHEN 'Cancelled' THEN 3
    ELSE 4
END;
```

**13. Conditional counts**

```sql
SELECT
    COUNT(*) FILTER (WHERE status = 'Shipped') AS shipped_count,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled_count
FROM orders_demo;
```

**14. Shipped revenue and average**

```sql
SELECT
    SUM(amount) FILTER (WHERE status = 'Shipped') AS shipped_revenue,
    AVG(amount) FILTER (WHERE status = 'Shipped') AS average_shipped_amount
FROM orders_demo;
```

## 11.3 String solutions

**15. Uppercase and lowercase names**

```sql
SELECT UPPER(customer_name), LOWER(customer_name)
FROM customers_demo;
```

**16. Name lengths**

```sql
SELECT customer_name, LENGTH(customer_name)
FROM customers_demo;
```

**17. Trim text**

```sql
SELECT TRIM('   SQL functions   ') AS cleaned_text;
```

**18. Email username and domain**

```sql
SELECT
    email,
    SPLIT_PART(email, '@', 1) AS username,
    SPLIT_PART(email, '@', 2) AS domain
FROM customers_demo
WHERE email IS NOT NULL;
```

**19. Replace spaces**

```sql
SELECT REPLACE(customer_name, ' ', '_') AS username_style
FROM customers_demo;
```

**20. Names beginning with S**

```sql
SELECT *
FROM customers_demo
WHERE customer_name ILIKE 'S%';
```

**21. First and last three characters**

```sql
SELECT
    customer_name,
    LEFT(customer_name, 3) AS first_three,
    RIGHT(customer_name, 3) AS last_three
FROM customers_demo;
```

**22. Names grouped by city**

```sql
SELECT
    city,
    STRING_AGG(customer_name, ', ' ORDER BY customer_name) AS customer_names
FROM customers_demo
WHERE city IS NOT NULL
GROUP BY city;
```

## 11.4 Numeric solutions

**23. Discounted amount**

```sql
SELECT
    order_id,
    ROUND(amount * (1 - COALESCE(discount, 0) / 100.0), 2) AS discounted_amount
FROM orders_demo;
```

**24. Absolute difference**

```sql
SELECT ABS(125.50 - 100.25) AS difference;
```

**25. Integer vs numeric division**

```sql
SELECT
    5 / 2 AS integer_result,
    5::NUMERIC / 2 AS decimal_result;
```

**26. Rounding functions**

```sql
SELECT
    ROUND(4.78::NUMERIC, 1),
    CEIL(4.78),
    FLOOR(4.78),
    TRUNC(4.78, 1),
    FLOOR(-4.2),
    TRUNC(-4.2);
```

**27. Safe percentage**

```sql
SELECT part / NULLIF(total, 0) * 100 AS percentage
FROM measurements;
```

**28. Random integer from 1 to 100**

```sql
SELECT FLOOR(RANDOM() * 100 + 1)::INTEGER AS random_number;
```

## 11.5 Date/time solutions

**29. Current date and timestamp**

```sql
SELECT CURRENT_DATE, CURRENT_TIMESTAMP;
```

**30. Date components**

```sql
SELECT
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    EXTRACT(DAY FROM order_date) AS day,
    EXTRACT(ISODOW FROM order_date) AS weekday
FROM orders_demo;
```

**31. Monthly totals**

```sql
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(amount) AS total_amount
FROM orders_demo
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

**32. March 2026 orders**

```sql
SELECT *
FROM orders_demo
WHERE order_date >= TIMESTAMP '2026-03-01 00:00:00'
  AND order_date <  TIMESTAMP '2026-04-01 00:00:00';
```

**33. Time from order to shipment**

```sql
SELECT order_id, shipped_at - order_date AS shipping_duration
FROM orders_demo
WHERE shipped_at IS NOT NULL;
```

**34. Calendar days since order**

```sql
SELECT order_id, CURRENT_DATE - order_date::DATE AS days_since_order
FROM orders_demo;
```

**35. Format order timestamp**

```sql
SELECT
    order_id,
    TO_CHAR(order_date, 'DD-MM-YYYY HH24:MI') AS formatted_order_date
FROM orders_demo;
```

**36. TIMESTAMP vs TIMESTAMPTZ**

`TIMESTAMP` stores a date and time without time-zone semantics. `TIMESTAMPTZ` represents an instant and is displayed according to the session time zone. Use `TIMESTAMPTZ` for events that must identify the same instant across regions.

---

# 12. Quick Revision Reference

## NULL functions and predicates

| Syntax | Purpose |
|---|---|
| `IS NULL` | Test for NULL |
| `IS NOT NULL` | Test for a non-NULL value |
| `COALESCE(a, b, c)` | First non-NULL argument |
| `NULLIF(a, b)` | NULL if `a` equals `b`; otherwise `a` |
| `a IS DISTINCT FROM b` | NULL-safe distinctness comparison |
| `a IS NOT DISTINCT FROM b` | NULL-safe equality-style comparison |

## Conditional expressions

| Syntax | Purpose |
|---|---|
| `CASE WHEN ... THEN ... ELSE ... END` | Conditional result |
| `CASE expression WHEN value THEN ... END` | Equality-based alternatives |
| `GREATEST(a, b, c)` | Largest argument |
| `LEAST(a, b, c)` | Smallest argument |
| `FILTER (WHERE condition)` | Filter input rows to an aggregate |

## String functions

| Function / operator | Purpose |
|---|---|
| `UPPER(text)` | Uppercase |
| `LOWER(text)` | Lowercase |
| `LENGTH(text)` | Character count |
| `OCTET_LENGTH(text)` | Byte count |
| `TRIM(text)` | Remove boundary spaces/characters |
| `SUBSTRING(text FROM start FOR count)` | Extract substring |
| `LEFT(text, n)` / `RIGHT(text, n)` | First/last characters |
| `REPLACE(text, old, new)` | Literal replacement |
| `POSITION(sub IN text)` / `STRPOS(text, sub)` | Find substring position |
| `SPLIT_PART(text, delimiter, field)` | Extract delimiter-separated field |
| `CONCAT(...)` | Concatenate values, treating NULL arguments as empty |
| `CONCAT_WS(sep, ...)` | Join non-NULL values with a separator |
| `text1 || text2` | String concatenation operator |
| `LIKE` / `ILIKE` | Wildcard pattern matching |
| `REGEXP_REPLACE(...)` | Regex-based replacement |
| `STRING_AGG(...)` | Combine text values across rows |

## Numeric functions

| Function / operator | Purpose |
|---|---|
| `ABS(x)` | Absolute value |
| `ROUND(x, n)` | Round to `n` decimal places |
| `TRUNC(x, n)` | Truncate to `n` decimal places |
| `CEIL(x)` / `CEILING(x)` | Round upward |
| `FLOOR(x)` | Round downward |
| `MOD(a, b)` / `a % b` | Remainder |
| `POWER(a, b)` / `a ^ b` | Exponentiation |
| `SQRT(x)` | Square root |
| `SIGN(x)` | Sign of number |
| `RANDOM()` | Pseudo-random fraction from 0 to less than 1 |
| `PI()` | Pi constant |
| `NULLIF(x, 0)` | Useful denominator guard |

## Date/time functions and syntax

| Function / syntax | Purpose |
|---|---|
| `CURRENT_DATE` | Current date |
| `CURRENT_TIMESTAMP` / `NOW()` | Transaction-start timestamp |
| `STATEMENT_TIMESTAMP()` | Current statement start time |
| `CLOCK_TIMESTAMP()` | Actual wall-clock time |
| `EXTRACT(YEAR FROM ts)` | Extract date/time component |
| `DATE_PART('year', ts)` | Alternative extraction syntax |
| `DATE_TRUNC('month', ts)` | Truncate to period boundary |
| `AGE(date1, date2)` | Calendar-style interval difference |
| `TO_CHAR(value, format)` | Format as text |
| `TO_DATE(text, format)` | Parse date text |
| `TO_TIMESTAMP(text, format)` | Parse timestamp text |
| `ts + INTERVAL '7 days'` | Add interval |
| `ts1 - ts2` | Difference between temporal values |
| `AT TIME ZONE` | Interpret or convert time-zone context |

---

# 13. Final Learning Checklist

## NULL and COALESCE

- [ ] I understand what NULL means and how it differs from zero and empty text.
- [ ] I understand TRUE, FALSE, and UNKNOWN in SQL conditions.
- [ ] I can use `IS NULL` and `IS NOT NULL` correctly.
- [ ] I can use `COALESCE` for justified fallback values.
- [ ] I can use `NULLIF` to handle special values and prevent division by zero.
- [ ] I understand how NULL affects aggregate functions and `NOT IN`.
- [ ] I know when `IS DISTINCT FROM` is useful.

## Conditional logic

- [ ] I can write searched CASE expressions.
- [ ] I can write simple CASE expressions.
- [ ] I understand why CASE condition order matters.
- [ ] I can use CASE in SELECT, ORDER BY, and aggregate calculations.
- [ ] I know how PostgreSQL's aggregate `FILTER` clause works.
- [ ] I can use `GREATEST` and `LEAST` appropriately.

## String functions

- [ ] I can concatenate strings and understand NULL behaviour.
- [ ] I can use UPPER, LOWER, LENGTH, and TRIM.
- [ ] I can extract and replace parts of text.
- [ ] I can split delimited text with SPLIT_PART.
- [ ] I can search using LIKE and ILIKE.
- [ ] I understand the purpose of regular expressions.
- [ ] I can aggregate text with STRING_AGG.

## Numeric functions

- [ ] I understand integer division versus numeric division.
- [ ] I can use ABS, ROUND, TRUNC, CEIL, and FLOOR.
- [ ] I can use MOD, POWER, SQRT, and SIGN.
- [ ] I can prevent division-by-zero errors.
- [ ] I understand why NUMERIC is often appropriate for exact decimal values.
- [ ] I can calculate percentages, discounts, and differences.

## Date and time functions

- [ ] I understand DATE, TIME, TIMESTAMP, TIMESTAMPTZ, and INTERVAL.
- [ ] I can retrieve the current date and timestamp.
- [ ] I can extract date/time components.
- [ ] I can group timestamps into months or other periods with DATE_TRUNC.
- [ ] I can add and subtract dates, timestamps, and intervals.
- [ ] I can format and parse date/time values.
- [ ] I understand session time zones and `AT TIME ZONE`.
- [ ] I can write safe half-open timestamp range filters.

---

# 14. Recommended Practice Method

1. Read one topic section and identify the functions and operators it introduces.
2. Open the corresponding `.sql` file in that subfolder and execute the examples in PostgreSQL using the repository's database workflow.
3. Change the input values and predict the result before executing each query.
4. Reproduce the examples without looking at the notes.
5. Complete the exercises before checking the solutions.
6. For every function, be able to explain its purpose, syntax, arguments, return behaviour, NULL behaviour, and one practical use case.
7. Keep date/time values typed as date/time data and numeric values typed as numeric data; format only when needed for output.

**Completion standard:** You should be able to combine NULL handling, conditional logic, string transformations, numeric calculations, and date/time operations in a readable PostgreSQL query—not merely memorise function names.
