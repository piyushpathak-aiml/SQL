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

| student_id | student_name | courses           |
| ---------: | ------------ | ----------------- |
|          1 | Asha         | SQL, Python, Java |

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
