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

| Database                                                     | DBMS                                                                              |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| An organised collection of data.                             | Software that manages databases.                                                  |
| Contains the stored information.                             | Provides tools and rules to create, query, secure, and maintain that information. |
| Example: a college database containing students and courses. | Example: PostgreSQL managing that college database.                               |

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

SQL is declarative: you generally describe _what result you want_, while the database system determines how to execute the query.

## 1.7 What is PostgreSQL?

**PostgreSQL** is a powerful, open-source object-relational database management system (often shortened to ORDBMS or described simply as a relational DBMS). It supports SQL, transactions, constraints, indexes, views, functions, extensions, and many advanced data types and features.

For this repository, PostgreSQL is the database system used for practice. SQL examples should therefore use PostgreSQL-compatible syntax.

### SQL vs. PostgreSQL

| SQL                                                                 | PostgreSQL                                                                                        |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| A database query language.                                          | A database management system.                                                                     |
| Defines the language used to communicate with relational databases. | Implements SQL and provides database storage, execution, administration, and additional features. |
| SQL syntax has standard elements and implementation differences.    | PostgreSQL supports standard SQL features plus PostgreSQL-specific syntax and capabilities.       |

**Remember:** SQL is the language; PostgreSQL is one system that understands and executes it.
