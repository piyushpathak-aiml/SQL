# SQL Data Querying — Complete Study Notes

> **Purpose:** These notes provide a structured learning and revision reference for the topics in `03-Data-Querying`. Examples use **PostgreSQL**. They cover the concepts represented by the folder's three topic areas: `SELECT`, `WHERE and Operators`, and `Ordering and Limiting`.
>
> **How to use:** Read each section, run the examples against a practice database, then complete the exercises without looking at the solutions. SQL keywords are conventionally written in uppercase for readability; PostgreSQL accepts lowercase keywords too.

---

## Contents

1. [Introduction to Data Querying](#1-introduction-to-data-querying)
2. [A Practice Table for the Examples](#2-a-practice-table-for-the-examples)
3. [SELECT — Retrieving Data](#3-select--retrieving-data)
4. [WHERE and Operators — Filtering Rows](#4-where-and-operators--filtering-rows)
5. [Ordering and Limiting Results](#5-ordering-and-limiting-results)
6. [Understanding the Logical Order of a Query](#6-understanding-the-logical-order-of-a-query)
7. [NULL: Important Filtering Rules](#7-null-important-filtering-rules)
8. [Common Errors and Best Practices](#8-common-errors-and-best-practices)
9. [Practice Exercises](#9-practice-exercises)
10. [Quick Revision Reference](#10-quick-revision-reference)
11. [Completion Checklist](#11-completion-checklist)

---

# 1. Introduction to Data Querying

A database can contain thousands or millions of records. Data querying is the process of requesting specific information from that stored data.

For example, a college database might contain every student, while a query can retrieve only:

- the names of students in the AI-ML department;
- students whose attendance is below a chosen threshold;
- the five students with the highest marks;
- students admitted after a particular date.

The central SQL command for retrieving data is `SELECT`.

A basic query follows this pattern:

```sql
SELECT column_name
FROM table_name;
```

A query can be extended with clauses such as:

```sql
SELECT column_name
FROM table_name
WHERE condition
ORDER BY column_name
LIMIT number_of_rows;
```

Each clause has a distinct purpose:

| Clause | Purpose |
|---|---|
| `SELECT` | Chooses which columns or expressions to return. |
| `FROM` | Identifies the source table or other data source. |
| `WHERE` | Filters individual rows according to a condition. |
| `ORDER BY` | Sorts the resulting rows. |
| `LIMIT` | Restricts the number of rows returned. |
| `OFFSET` | Skips a specified number of rows before returning results. |

**Important distinction:** A query retrieves data; it does not normally modify the stored rows. Commands such as `INSERT`, `UPDATE`, and `DELETE` are used to change data and are covered in the SQL Commands folder.

# 2. A Practice Table for the Examples

The following examples use a simple `students` table. Create it in a practice database if you want to execute the examples independently.

```sql
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    department VARCHAR(30),
    age INTEGER,
    marks NUMERIC(5, 2),
    city VARCHAR(50),
    admission_date DATE,
    scholarship BOOLEAN
);

INSERT INTO students
    (student_id, first_name, last_name, department, age, marks, city, admission_date, scholarship)
VALUES
    (1, 'Aarav', 'Shah', 'AI-ML', 19, 91.50, 'Ahmedabad', '2026-07-15', TRUE),
    (2, 'Diya', 'Patel', 'CSE', 18, 86.00, 'Vadodara', '2026-07-18', FALSE),
    (3, 'Kabir', 'Mehta', 'AI-ML', 20, 78.50, 'Surat', '2025-07-20', NULL),
    (4, 'Anaya', 'Desai', 'IT', 19, 94.00, 'Ahmedabad', '2026-07-12', TRUE),
    (5, 'Vivaan', 'Joshi', 'CSE', 21, 67.00, 'Rajkot', '2024-07-10', FALSE),
    (6, 'Sara', 'Trivedi', 'AI-ML', 18, 88.75, 'Surat', '2026-07-21', TRUE),
    (7, 'Reyansh', 'Rao', 'IT', 20, 72.00, 'Vadodara', '2025-07-16', FALSE),
    (8, 'Ira', 'Kapoor', 'CSE', 19, 95.25, 'Ahmedabad', '2026-07-11', NULL);
```

Inspect the table:

```sql
SELECT *
FROM students;
```

The examples assume this table and its sample rows exist. If you run the setup more than once, either drop and recreate the practice table or use a fresh database/schema. Do not run setup scripts against important data.

# 3. SELECT — Retrieving Data

## 3.1 What is SELECT?

`SELECT` retrieves data from one or more sources. The columns, calculations, constants, and expressions written after `SELECT` determine what appears in the result.

**Syntax:**

```sql
SELECT column1, column2, ...
FROM table_name;
```

Example:

```sql
SELECT first_name, department
FROM students;
```

This returns only the `first_name` and `department` columns. It does not return every column in the table.

## 3.2 Selecting all columns with asterisk (`*`)

The asterisk means all columns from the selected source.

```sql
SELECT *
FROM students;
```

Use `*` when exploring an unfamiliar table or when all columns are genuinely needed. In application queries and long-term scripts, explicitly listing required columns is usually clearer and more robust: it avoids retrieving unnecessary data and makes the expected output obvious.

## 3.3 Selecting individual columns

You can select one or many columns, separated by commas.

```sql
SELECT first_name
FROM students;

SELECT first_name, last_name, marks
FROM students;
```

The order of the columns in the result follows the order in the `SELECT` list, not necessarily their physical order in the table.

## 3.4 Column aliases with AS

An alias gives a column or expression a temporary display name in the query result. It does not rename the actual table column.

```sql
SELECT
    first_name AS student_name,
    marks AS exam_marks
FROM students;
```

`AS` is optional for column aliases in PostgreSQL:

```sql
SELECT marks exam_marks
FROM students;
```

For clarity, especially while learning, prefer `AS`.

Aliases containing spaces or mixed-case spelling need double quotes:

```sql
SELECT marks AS "Final Marks"
FROM students;
```

PostgreSQL folds unquoted identifiers to lowercase. Double quotes preserve the exact case and characters, so use quoted aliases only when the output label requires them.

## 3.5 Expressions and calculated columns

`SELECT` can return calculations, not just stored columns.

```sql
SELECT
    first_name,
    marks,
    marks + 5 AS marks_after_bonus
FROM students;
```

The calculated value is produced in the query result. This expression does not update the stored `marks` value.

Other examples:

```sql
SELECT
    first_name,
    age,
    age + 1 AS age_next_year
FROM students;

SELECT
    first_name,
    marks,
    marks * 2 AS doubled_marks
FROM students;
```

Arithmetic operators are covered in detail in the operators section.

## 3.6 Selecting constants and expressions

A query can return a value even without reading a table:

```sql
SELECT 10 AS quantity, 'SQL' AS subject, TRUE AS is_active;
```

This is useful for checking expressions, testing functions, and returning calculated values.

## 3.7 DISTINCT — Removing duplicate result rows

`DISTINCT` removes duplicate combinations from the selected output columns.

```sql
SELECT DISTINCT department
FROM students;
```

If several students belong to the same department, that department appears once.

With multiple columns, uniqueness applies to the **combination** of selected values:

```sql
SELECT DISTINCT department, city
FROM students;
```

This returns each unique department-and-city pair. It does not independently make each column unique.

`DISTINCT` applies to the query result; it does not delete or modify duplicate records in the table.

### DISTINCT versus ALL

`ALL` is the default behaviour: duplicate rows are retained.

```sql
SELECT ALL department
FROM students;
```

Writing `ALL` is usually unnecessary. `DISTINCT` is used when duplicate result rows must be removed.

## 3.8 DISTINCT ON in PostgreSQL

PostgreSQL provides `DISTINCT ON`, an extension that selects the first row from each group of equal values in the specified expressions.

```sql
SELECT DISTINCT ON (department)
    department,
    first_name,
    marks
FROM students
ORDER BY department, marks DESC;
```

This returns one student per department: the student with the highest marks in that department, according to the ordering. If you use `DISTINCT ON`, the `DISTINCT ON` expressions must match the leftmost expressions in `ORDER BY`.

Without a suitable `ORDER BY`, the row chosen from each group is not predictably defined. `DISTINCT ON` is PostgreSQL-specific and is not standard SQL syntax.

## 3.9 Selecting from multiple sources

A `SELECT` query can read from more than one table. The relationship between the sources must be expressed correctly, commonly with a `JOIN`.

```sql
SELECT s.first_name, d.department_name
FROM students AS s
JOIN departments AS d
    ON s.department = d.department_code;
```

This is a preview only; joins are covered in the Combining Data folder. Avoid listing multiple tables in `FROM` without a relationship condition unless a Cartesian product is deliberately required.

## 3.10 Comments in SQL

Comments explain code and are ignored by the SQL engine.

Single-line comment:

```sql
-- Retrieve each student's name and marks
SELECT first_name, marks
FROM students;
```

Multi-line comment:

```sql
/*
  This query returns the students
  and their respective departments.
*/
SELECT first_name, department
FROM students;
```

Comments are useful for documenting the purpose of a query, explaining non-obvious logic, and separating sections in a learning script.

# 4. WHERE and Operators — Filtering Rows

## 4.1 What is WHERE?

`WHERE` filters rows according to a condition. Only rows for which the condition evaluates to `TRUE` are returned. Rows evaluating to `FALSE` or `UNKNOWN` are not returned.

**Syntax:**

```sql
SELECT column1, column2
FROM table_name
WHERE condition;
```

Example:

```sql
SELECT first_name, department
FROM students
WHERE department = 'AI-ML';
```

This returns students whose department is exactly `AI-ML`.

## 4.2 Comparison operators

Comparison operators compare two values and produce a Boolean result (or `UNKNOWN` when `NULL` is involved).

| Operator | Meaning | Example |
|---|---|---|
| `=` | Equal to | `age = 19` |
| `<>` | Not equal to | `department <> 'CSE'` |
| `!=` | Not equal to (PostgreSQL-supported alternative) | `department != 'CSE'` |
| `>` | Greater than | `marks > 80` |
| `<` | Less than | `age < 20` |
| `>=` | Greater than or equal to | `marks >= 90` |
| `<=` | Less than or equal to | `age <= 19` |

Examples:

```sql
-- Marks greater than 80
SELECT * FROM students
WHERE marks > 80;

-- Students aged 19 or above
SELECT * FROM students
WHERE age >= 19;

-- Students not in CSE
SELECT * FROM students
WHERE department <> 'CSE';
```

For standard SQL portability, `<>` is the conventional not-equal operator. PostgreSQL also accepts `!=`.

## 4.3 AND operator

`AND` requires **both** conditions to be true.

```sql
SELECT *
FROM students
WHERE department = 'AI-ML'
  AND marks >= 85;
```

Only AI-ML students with at least 85 marks are returned.

Truth table:

| Condition A | Condition B | A AND B |
|---|---|---|
| TRUE | TRUE | TRUE |
| TRUE | FALSE | FALSE |
| FALSE | TRUE | FALSE |
| FALSE | FALSE | FALSE |

If either condition is false, the combined `AND` condition is false.

## 4.4 OR operator

`OR` requires at least one condition to be true.

```sql
SELECT *
FROM students
WHERE city = 'Ahmedabad'
   OR city = 'Surat';
```

This returns students from Ahmedabad or Surat.

Truth table:

| Condition A | Condition B | A OR B |
|---|---|---|
| TRUE | TRUE | TRUE |
| TRUE | FALSE | TRUE |
| FALSE | TRUE | TRUE |
| FALSE | FALSE | FALSE |

## 4.5 NOT operator

`NOT` reverses a Boolean condition: true becomes false, and false becomes true. With SQL's three-valued logic, `NOT UNKNOWN` remains `UNKNOWN`.

```sql
SELECT *
FROM students
WHERE NOT (department = 'CSE');
```

This does not include rows where `department` is `NULL`, because the comparison is unknown and remains unknown after `NOT`.

## 4.6 Combining AND, OR, and NOT

Use parentheses to make the intended logic explicit.

```sql
SELECT *
FROM students
WHERE department = 'AI-ML'
  AND (city = 'Ahmedabad' OR city = 'Surat');
```

This means: AI-ML students who are from either Ahmedabad or Surat.

Without parentheses, operator precedence can change the meaning. SQL evaluates `NOT` before `AND`, and `AND` before `OR`.

For example:

```sql
WHERE department = 'AI-ML'
  AND city = 'Ahmedabad'
   OR city = 'Surat'
```

is interpreted as:

```sql
WHERE (department = 'AI-ML' AND city = 'Ahmedabad')
   OR city = 'Surat'
```

That includes every student from Surat, regardless of department. Parentheses prevent this common logical mistake.

## 4.7 BETWEEN — Checking a range

`BETWEEN` checks whether a value falls within an inclusive range. Both endpoints are included.

```sql
SELECT *
FROM students
WHERE marks BETWEEN 80 AND 90;
```

This is equivalent to:

```sql
WHERE marks >= 80 AND marks <= 90
```

For values outside the range:

```sql
SELECT *
FROM students
WHERE marks NOT BETWEEN 80 AND 90;
```

If either the tested value or a boundary is `NULL`, the result may be unknown and the row will not pass the `WHERE` filter.

## 4.8 IN — Matching any value in a list

`IN` checks whether a value matches any value in a specified list.

```sql
SELECT *
FROM students
WHERE department IN ('AI-ML', 'CSE');
```

Equivalent logic for non-NULL list values:

```sql
WHERE department = 'AI-ML'
   OR department = 'CSE'
```

`NOT IN` checks that the value does not match any item:

```sql
SELECT *
FROM students
WHERE department NOT IN ('AI-ML', 'CSE');
```

**Important NULL warning:** If a `NOT IN` list contains `NULL`, comparisons can evaluate to unknown, often causing no rows to match. For exclusion against a subquery, `NOT EXISTS` is often safer. Also remember that rows whose tested column is `NULL` do not pass `NOT IN`.

## 4.9 LIKE — Pattern matching

`LIKE` matches text against a pattern.

| Wildcard | Meaning |
|---|---|
| `%` | Zero or more characters |
| `_` | Exactly one character |

Examples:

```sql
-- Names beginning with A
SELECT * FROM students
WHERE first_name LIKE 'A%';

-- Names ending with a
SELECT * FROM students
WHERE first_name LIKE '%a';

-- Names containing ar
SELECT * FROM students
WHERE first_name LIKE '%ar%';

-- Names with exactly four characters
SELECT * FROM students
WHERE first_name LIKE '____';
```

`LIKE` is case-sensitive in PostgreSQL for ordinary text comparisons. For case-insensitive matching, PostgreSQL provides `ILIKE`:

```sql
SELECT * FROM students
WHERE first_name ILIKE 'a%';
```

`ILIKE` is a PostgreSQL extension, not standard SQL.

### Escaping wildcard characters

If you want to search for a literal `%` or `_`, escape it rather than treating it as a wildcard.

```sql
SELECT *
FROM some_table
WHERE some_text LIKE '%\%%' ESCAPE '\';
```

This searches for a literal percent sign anywhere in `some_text`. The escape character and pattern should be chosen carefully, especially when writing SQL strings through another programming language.

## 4.10 IS NULL and IS NOT NULL

`NULL` represents missing, unknown, or unavailable information. It is not the same as zero, an empty string, or `FALSE`.

Do not test for `NULL` using `= NULL` or `<> NULL`.

Incorrect:

```sql
WHERE scholarship = NULL;
```

Correct:

```sql
SELECT *
FROM students
WHERE scholarship IS NULL;
```

To find rows with a known value:

```sql
SELECT *
FROM students
WHERE scholarship IS NOT NULL;
```

## 4.11 Arithmetic operators

Arithmetic operators can be used in expressions and filters.

| Operator | Operation | Example |
|---|---|---|
| `+` | Addition | `marks + 5` |
| `-` | Subtraction | `marks - 5` |
| `*` | Multiplication | `marks * 2` |
| `/` | Division | `marks / 2` |
| `%` | Modulo (remainder) | `student_id % 2` |
| `^` | Exponentiation in PostgreSQL | `2 ^ 3` |

Examples:

```sql
SELECT first_name, marks + 5 AS adjusted_marks
FROM students;

SELECT *
FROM students
WHERE student_id % 2 = 0;
```

The second query returns rows whose IDs are even. PostgreSQL's `^` operator performs exponentiation for numeric values; it is not the bitwise XOR operator in PostgreSQL.

Division behaviour depends on data types. Integer divided by integer produces an integer result in PostgreSQL, truncating the fractional part. Use a numeric operand when you need a fractional result:

```sql
SELECT 5 / 2 AS integer_result,
       5.0 / 2 AS decimal_result;
```

## 4.12 Concatenation operator

PostgreSQL uses `||` to concatenate text values.

```sql
SELECT
    first_name || ' ' || last_name AS full_name
FROM students;
```

If either operand is `NULL`, ordinary concatenation with `||` produces `NULL`. PostgreSQL's `CONCAT()` function treats NULL arguments as empty strings:

```sql
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM students;
```

String functions and expressions are explored further in the SQL Functions and Expressions folder.

## 4.13 Combining conditions with parentheses — worked examples

Find AI-ML or CSE students with marks of at least 85:

```sql
SELECT first_name, department, marks
FROM students
WHERE department IN ('AI-ML', 'CSE')
  AND marks >= 85;
```

Find students who are either from Ahmedabad with marks above 90, or from Surat with marks above 80:

```sql
SELECT first_name, city, marks
FROM students
WHERE (city = 'Ahmedabad' AND marks > 90)
   OR (city = 'Surat' AND marks > 80);
```

Find students aged 18–20, excluding CSE:

```sql
SELECT first_name, age, department
FROM students
WHERE age BETWEEN 18 AND 20
  AND department <> 'CSE';
```

# 5. Ordering and Limiting Results

## 5.1 ORDER BY — Sorting query results

`ORDER BY` sorts the rows returned by a query.

**Syntax:**

```sql
SELECT column1, column2
FROM table_name
ORDER BY column_name [ASC | DESC];
```

- `ASC` means ascending order (smallest to largest, A to Z, earliest to latest).
- `DESC` means descending order (largest to smallest, Z to A, latest to earliest).
- If neither is specified, PostgreSQL uses ascending order by default.

Example:

```sql
SELECT first_name, marks
FROM students
ORDER BY marks ASC;
```

Highest marks first:

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC;
```

## 5.2 Sorting text values

Text is sorted according to the active collation and its comparison rules.

```sql
SELECT first_name, city
FROM students
ORDER BY first_name ASC;
```

Do not assume every language or collation sorts text identically. For simple English names, the result will generally appear alphabetically, but locale and collation settings can affect ordering.

## 5.3 Sorting by multiple columns

You can sort by more than one column. PostgreSQL applies the first sort key; when values tie, it applies the next key, and so on.

```sql
SELECT first_name, department, marks
FROM students
ORDER BY department ASC, marks DESC;
```

This sorts by department alphabetically and, within each department, by marks from highest to lowest.

Another example:

```sql
SELECT first_name, city, age
FROM students
ORDER BY city ASC, age DESC, first_name ASC;
```

## 5.4 Sorting by an expression

You can sort by a column, expression, or output position.

```sql
SELECT first_name, marks, marks + 5 AS adjusted_marks
FROM students
ORDER BY marks + 5 DESC;
```

PostgreSQL also permits ordering by the output column's ordinal position:

```sql
SELECT first_name, marks
FROM students
ORDER BY 2 DESC;
```

Here, `2` refers to the second expression in the `SELECT` list. Although valid, ordinal positions can make queries harder to maintain when the selected columns are reordered. Prefer explicit column names or expressions for clarity.

## 5.5 NULL values in sorting

PostgreSQL supports explicit control over where NULL values appear:

- `NULLS FIRST` places NULL values before non-NULL values.
- `NULLS LAST` places NULL values after non-NULL values.

```sql
SELECT first_name, scholarship
FROM students
ORDER BY scholarship ASC NULLS LAST;
```

PostgreSQL's default is `NULLS LAST` for ascending order and `NULLS FIRST` for descending order. State the desired placement explicitly when it matters.

## 5.6 LIMIT — Restricting the number of rows

`LIMIT` restricts how many rows a query returns.

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC
LIMIT 3;
```

This returns at most three rows. With the ordering shown, they are the three highest-mark students.

Without `ORDER BY`, the database is free to return rows in an unspecified order. Therefore, `LIMIT` without a deterministic ordering does not reliably mean “the first” or “the highest” records.

## 5.7 OFFSET — Skipping rows

`OFFSET` skips a specified number of rows before returning the remaining results.

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC
OFFSET 2;
```

This skips the first two rows in the sorted result and returns the rest.

`LIMIT` and `OFFSET` can be combined:

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC
LIMIT 3 OFFSET 2;
```

This skips two rows and then returns up to three rows.

## 5.8 Pagination

Pagination divides a large result into smaller pages. A common offset-based pattern is:

```sql
-- Page 1: rows 1–10
SELECT student_id, first_name, marks
FROM students
ORDER BY student_id
LIMIT 10 OFFSET 0;

-- Page 2: rows 11–20
SELECT student_id, first_name, marks
FROM students
ORDER BY student_id
LIMIT 10 OFFSET 10;

-- Page 3: rows 21–30
SELECT student_id, first_name, marks
FROM students
ORDER BY student_id
LIMIT 10 OFFSET 20;
```

General formula for page-number-based pagination:

```text
OFFSET = (page_number - 1) * page_size
```

For example, page 4 with 10 rows per page has an offset of `(4 - 1) * 10 = 30`.

Always use a stable ordering for pagination. If the sort key is not unique, add a unique tie-breaker such as the primary key:

```sql
SELECT student_id, first_name, marks
FROM students
ORDER BY marks DESC, student_id ASC
LIMIT 10 OFFSET 20;
```

For very large datasets, large offsets can become inefficient. Keyset pagination (also called seek pagination) can be more efficient, but it requires a suitable stable ordering and a cursor condition. Example for ascending student IDs:

```sql
SELECT student_id, first_name
FROM students
WHERE student_id > 100
ORDER BY student_id
LIMIT 10;
```

The value `100` represents the last ID from the previous page in this illustration.

## 5.9 FETCH FIRST / FETCH NEXT

Standard SQL also provides `FETCH` syntax. PostgreSQL supports it:

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC
FETCH FIRST 3 ROWS ONLY;
```

`FETCH NEXT 3 ROWS ONLY` is also valid. `LIMIT` is widely used in PostgreSQL examples; `FETCH` can be useful when writing SQL closer to the standard.

## 5.10 WITH TIES

PostgreSQL supports `FETCH ... WITH TIES`, which can return additional rows tied with the last row according to the `ORDER BY` values:

```sql
SELECT first_name, marks
FROM students
ORDER BY marks DESC
FETCH FIRST 3 ROWS WITH TIES;
```

If multiple students tie on the marks value at the cutoff, all rows tied at that boundary are included. `WITH TIES` requires `ORDER BY`.

# 6. Understanding the Logical Order of a Query

A query is written in one order, but SQL logically processes its clauses in a different order. A simplified logical order for the clauses covered here is:

1. `FROM` — identify the source.
2. `WHERE` — filter source rows.
3. `SELECT` — calculate and choose output expressions.
4. `DISTINCT` — remove duplicate output rows.
5. `ORDER BY` — sort the result.
6. `LIMIT` / `OFFSET` or `FETCH` — restrict the returned rows.

This is a conceptual logical order, not a guarantee about the database's physical execution plan. PostgreSQL's query planner may choose a different physical strategy while preserving the query's required result.

Example:

```sql
SELECT DISTINCT department
FROM students
WHERE age >= 19
ORDER BY department
LIMIT 2;
```

Conceptually:

- read rows from `students`;
- retain rows whose age is at least 19;
- produce the department values;
- remove duplicate department values;
- sort the remaining departments;
- return no more than two rows.

### Why SELECT aliases are not normally available in WHERE

Because `WHERE` is logically evaluated before the `SELECT` list is produced, a column alias defined in `SELECT` generally cannot be used in `WHERE`.

Incorrect:

```sql
SELECT marks + 5 AS adjusted_marks
FROM students
WHERE adjusted_marks > 90;
```

Correct — repeat the expression:

```sql
SELECT marks + 5 AS adjusted_marks
FROM students
WHERE marks + 5 > 90;
```

Or use a subquery/CTE to create an outer query that can refer to the alias:

```sql
SELECT adjusted_marks
FROM (
    SELECT marks + 5 AS adjusted_marks
    FROM students
) AS result
WHERE adjusted_marks > 90;
```

Subqueries and CTEs are covered in the Combining Data and Advanced SQL folders.

# 7. NULL: Important Filtering Rules

SQL uses three-valued logic for conditions involving `NULL`:

- `TRUE`
- `FALSE`
- `UNKNOWN`

`NULL` means the value is missing or unknown. It is not an ordinary value that can be compared using `=`.

Examples:

```sql
SELECT NULL = NULL;       -- NULL (UNKNOWN)
SELECT NULL <> 10;        -- NULL (UNKNOWN)
SELECT NULL IS NULL;      -- TRUE
SELECT NULL IS NOT NULL;  -- FALSE
```

In a `WHERE` clause, only `TRUE` rows are retained. Both `FALSE` and `UNKNOWN` rows are filtered out.

### Three-valued logic reference

| A | NOT A |
|---|---|
| TRUE | FALSE |
| FALSE | TRUE |
| UNKNOWN | UNKNOWN |

| A | B | A AND B |
|---|---|---|
| TRUE | UNKNOWN | UNKNOWN |
| FALSE | UNKNOWN | FALSE |
| UNKNOWN | UNKNOWN | UNKNOWN |

| A | B | A OR B |
|---|---|---|
| TRUE | UNKNOWN | TRUE |
| FALSE | UNKNOWN | UNKNOWN |
| UNKNOWN | UNKNOWN | UNKNOWN |

This explains why a condition such as `scholarship <> TRUE` does not include rows where `scholarship` is NULL. If you want false or missing values, write the logic explicitly:

```sql
SELECT *
FROM students
WHERE scholarship = FALSE
   OR scholarship IS NULL;
```

# 8. Common Errors and Best Practices

## 8.1 Forgetting quotes around text values

Incorrect:

```sql
SELECT * FROM students
WHERE department = AI-ML;
```

Correct:

```sql
SELECT * FROM students
WHERE department = 'AI-ML';
```

Text literals use single quotes. Double quotes are used for identifiers such as column or table names.

## 8.2 Using `= NULL`

Incorrect:

```sql
WHERE city = NULL
```

Correct:

```sql
WHERE city IS NULL
```

## 8.3 Forgetting parentheses around mixed AND/OR logic

Write the intended groups explicitly:

```sql
WHERE department = 'AI-ML'
  AND (city = 'Ahmedabad' OR city = 'Surat')
```

## 8.4 Using LIMIT without ORDER BY when order matters

A table has no guaranteed natural row order. Use `ORDER BY` to define which rows should be returned.

## 8.5 Assuming ORDER BY changes stored table order

`ORDER BY` sorts the query result only. It does not rearrange the physical table or permanently store rows in that order.

## 8.6 Confusing DISTINCT with data cleanup

`DISTINCT` removes duplicate rows from the output of that query. It does not remove duplicates from the underlying table.

## 8.7 Using `NOT IN` carelessly with NULL

A NULL inside a `NOT IN` list can make the condition unknown. Check for NULL values and consider `NOT EXISTS` for subquery-based exclusions.

## 8.8 Relying on SELECT column positions

`ORDER BY 2` works, but `ORDER BY marks DESC` is easier to understand and safer when the `SELECT` list changes.

## 8.9 Retrieving unnecessary columns

Prefer:

```sql
SELECT student_id, first_name, marks
FROM students;
```

over `SELECT *` when you know which columns are needed.

## 8.10 Using ambiguous column names

When querying multiple tables, qualify a column with its table name or alias:

```sql
SELECT s.first_name
FROM students AS s;
```

This becomes especially important when multiple tables contain columns with the same name.

## 8.11 Ignoring case sensitivity in pattern matching

In PostgreSQL, `LIKE` is case-sensitive for ordinary text. Use `ILIKE` when case-insensitive pattern matching is intended.

## 8.12 Not checking the result before building on it

During learning, run a query after adding each clause. Inspect the returned rows and confirm that the result matches the condition you intended.

## 8.13 Safe query workflow

1. Identify the table and columns needed.
2. Start with a small `SELECT`.
3. Add the `WHERE` condition and verify the matching rows.
4. Add parentheses for mixed logical conditions.
5. Add `ORDER BY` when a particular order is required.
6. Add `LIMIT` only after deciding which rows should rank first.
7. Check NULL handling and duplicate behaviour.
8. Format the query and use meaningful aliases.

# 9. Practice Exercises

Use the `students` table created in Section 2. Attempt these without looking at the solutions first.

## Beginner

1. Display every column and row from `students`.
2. Display only each student's first name and department.
3. Display first name, city, and marks, renaming `marks` to `exam_score`.
4. Display all unique department names.
5. Find students who belong to the AI-ML department.
6. Find students whose marks are greater than 80.
7. Find students who are 19 years old.
8. Find students who are not in the CSE department.

## Intermediate

9. Find AI-ML students with marks of at least 85.
10. Find students from Ahmedabad or Surat.
11. Find students aged between 18 and 20, inclusive.
12. Find students from AI-ML or IT using `IN`.
13. Find students whose first name begins with `A`.
14. Find students whose first name contains the letter sequence `ar`, case-insensitively.
15. Find students whose scholarship value is NULL.
16. Find students whose scholarship is either false or NULL.
17. Find students with an even `student_id`.
18. Find students who are from Ahmedabad and have marks above 90, or from Surat and have marks above 80.

## Ordering and limiting

19. Display students in ascending order of marks.
20. Display students from highest to lowest marks.
21. Sort by department ascending and marks descending within each department.
22. Return the three students with the highest marks.
23. Return the two students with the lowest marks.
24. Sort by marks descending and skip the first two rows; return the next three.
25. Display students with NULL scholarship values last.
26. Return the first three distinct department names in alphabetical order.
27. Return the top three rows by marks, including any ties at the cutoff.

## Challenge questions

28. Display each student's first name and a calculated column showing marks increased by 5, without changing the stored marks.
29. Find students who are not in CSE and whose city is not NULL. Explain why `department <> 'CSE'` alone does not include NULL departments.
30. Write a query that returns one highest-scoring student per department using PostgreSQL `DISTINCT ON`.
31. Write a paginated query for page 2 with a page size of 3, using a stable sort with `student_id` as a tie-breaker.
32. Explain the logical processing order of a query containing `FROM`, `WHERE`, `SELECT`, `DISTINCT`, `ORDER BY`, and `LIMIT`.

## Suggested solutions

<details>
<summary>Show solutions</summary>

```sql
-- 1
SELECT * FROM students;

-- 2
SELECT first_name, department FROM students;

-- 3
SELECT first_name, city, marks AS exam_score FROM students;

-- 4
SELECT DISTINCT department FROM students;

-- 5
SELECT * FROM students WHERE department = 'AI-ML';

-- 6
SELECT * FROM students WHERE marks > 80;

-- 7
SELECT * FROM students WHERE age = 19;

-- 8
SELECT * FROM students WHERE department <> 'CSE';

-- 9
SELECT * FROM students
WHERE department = 'AI-ML' AND marks >= 85;

-- 10
SELECT * FROM students
WHERE city IN ('Ahmedabad', 'Surat');

-- 11
SELECT * FROM students WHERE age BETWEEN 18 AND 20;

-- 12
SELECT * FROM students
WHERE department IN ('AI-ML', 'IT');

-- 13
SELECT * FROM students WHERE first_name LIKE 'A%';

-- 14
SELECT * FROM students WHERE first_name ILIKE '%ar%';

-- 15
SELECT * FROM students WHERE scholarship IS NULL;

-- 16
SELECT * FROM students
WHERE scholarship = FALSE OR scholarship IS NULL;

-- 17
SELECT * FROM students WHERE student_id % 2 = 0;

-- 18
SELECT * FROM students
WHERE (city = 'Ahmedabad' AND marks > 90)
   OR (city = 'Surat' AND marks > 80);

-- 19
SELECT * FROM students ORDER BY marks ASC;

-- 20
SELECT * FROM students ORDER BY marks DESC;

-- 21
SELECT * FROM students
ORDER BY department ASC, marks DESC;

-- 22
SELECT * FROM students
ORDER BY marks DESC, student_id ASC
LIMIT 3;

-- 23
SELECT * FROM students
ORDER BY marks ASC, student_id ASC
LIMIT 2;

-- 24
SELECT * FROM students
ORDER BY marks DESC, student_id ASC
LIMIT 3 OFFSET 2;

-- 25
SELECT * FROM students
ORDER BY scholarship ASC NULLS LAST;

-- 26
SELECT DISTINCT department
FROM students
ORDER BY department ASC
LIMIT 3;

-- 27
SELECT * FROM students
ORDER BY marks DESC
FETCH FIRST 3 ROWS WITH TIES;

-- 28
SELECT first_name, marks, marks + 5 AS adjusted_marks
FROM students;

-- 29
SELECT * FROM students
WHERE department <> 'CSE'
  AND city IS NOT NULL;

-- 30
SELECT DISTINCT ON (department)
    department, first_name, marks
FROM students
ORDER BY department, marks DESC, student_id ASC;

-- 31: page 2, page size 3
SELECT student_id, first_name, marks
FROM students
ORDER BY marks DESC, student_id ASC
LIMIT 3 OFFSET 3;
```

For question 29, if `department` itself can be NULL, add `department IS NOT NULL` if the intention is to exclude unknown departments explicitly. For question 30, the final `student_id` key provides deterministic tie-breaking if two students in a department have the same marks.

</details>

# 10. Quick Revision Reference

## Core query structure

```sql
SELECT [DISTINCT] column_or_expression
FROM table_name
WHERE condition
ORDER BY column [ASC | DESC] [NULLS FIRST | NULLS LAST]
LIMIT number_of_rows
OFFSET number_of_rows;
```

The square brackets indicate optional syntax elements; do not type the brackets themselves.

## Filtering operators

| Category | Operators / keywords |
|---|---|
| Equality | `=`, `<>`, `!=` |
| Comparison | `>`, `<`, `>=`, `<=` |
| Logical | `AND`, `OR`, `NOT` |
| Range | `BETWEEN`, `NOT BETWEEN` |
| List membership | `IN`, `NOT IN` |
| Pattern matching | `LIKE`, `ILIKE` (PostgreSQL) |
| NULL testing | `IS NULL`, `IS NOT NULL` |
| Arithmetic | `+`, `-`, `*`, `/`, `%`, `^` |
| Text concatenation | `||` |

## Clause purpose

| Clause | Main question it answers |
|---|---|
| `SELECT` | What should be displayed? |
| `FROM` | Where does the data come from? |
| `WHERE` | Which rows qualify? |
| `DISTINCT` | Which duplicate result rows should be removed? |
| `ORDER BY` | In what order should rows appear? |
| `LIMIT` | How many rows should be returned at most? |
| `OFFSET` | How many rows should be skipped first? |

## Key facts to remember

- `SELECT *` retrieves all columns.
- `AS` creates an output alias; it does not rename the stored column.
- `DISTINCT` removes duplicate result rows, not duplicate records in the table.
- `AND` requires all conditions to be true; `OR` requires at least one to be true.
- `BETWEEN` includes both endpoints.
- `%` in a `LIKE` pattern matches zero or more characters; `_` matches one character.
- Use `IS NULL`, not `= NULL`.
- `LIKE` is case-sensitive in PostgreSQL; `ILIKE` is case-insensitive.
- `ORDER BY` is required when a particular result order matters.
- `LIMIT` without a deterministic `ORDER BY` does not define which rows are selected.
- Add a unique tie-breaker to make pagination stable.
- `WHERE` is logically evaluated before `SELECT`, so a SELECT-list alias is not normally available in `WHERE`.
- Only rows for which the `WHERE` condition is TRUE are retained; FALSE and UNKNOWN are filtered out.

# 11. Completion Checklist

You should be able to do the following without relying on a tutorial:

- [ ] Explain what a query does and distinguish retrieval from data modification.
- [ ] Select all columns or only specific columns.
- [ ] Create readable output aliases.
- [ ] Calculate expressions in a `SELECT` list.
- [ ] Explain and use `DISTINCT` and PostgreSQL `DISTINCT ON`.
- [ ] Filter rows using comparison operators.
- [ ] Combine conditions with `AND`, `OR`, and `NOT` correctly.
- [ ] Use parentheses to control logical grouping.
- [ ] Filter ranges with `BETWEEN` and lists with `IN`.
- [ ] Search text patterns using `LIKE` and PostgreSQL `ILIKE`.
- [ ] Handle missing values using `IS NULL` and `IS NOT NULL`.
- [ ] Use arithmetic and concatenation expressions.
- [ ] Sort results by one or multiple columns.
- [ ] Control NULL placement in sorting.
- [ ] Return a limited number of rows with `LIMIT` or `FETCH`.
- [ ] Skip rows with `OFFSET` and build stable pagination queries.
- [ ] Explain the logical order of the query clauses covered here.
- [ ] Identify common query mistakes and correct them.

---

**End of Folder 3 — Data Querying Notes.**
