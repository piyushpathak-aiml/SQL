# 5. Tables, Rows, and Columns

## 5.1 What is a table?

A **table** is a database object that organises related data into rows and columns. Each table should represent one type of entity or relationship, such as students, products, orders, or course enrolments.

Example: a `students` table.

| student_id | first_name | age | course |
| ---------: | ---------- | --: | ------ |
|          1 | Asha       |  19 | CSE    |
|          2 | Ravi       |  20 | IT     |
|          3 | Meera      |  18 | CSE    |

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

| Term                       | Meaning                                                                                    |
| -------------------------- | ------------------------------------------------------------------------------------------ |
| Table                      | Collection of related rows and columns.                                                    |
| Row / record / tuple       | One stored record.                                                                         |
| Column / field / attribute | One property of the records.                                                               |
| Cell                       | One value at a row-column intersection.                                                    |
| Schema                     | Namespace containing the table.                                                            |
| Primary key                | Column or combination of columns that uniquely identifies a row.                           |
| Foreign key                | Column or combination of columns that references a key in another table or the same table. |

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
