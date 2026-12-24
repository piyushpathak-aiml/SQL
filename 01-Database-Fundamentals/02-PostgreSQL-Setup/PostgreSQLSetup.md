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

| Setting  | Common local value               | Meaning                                                               |
| -------- | -------------------------------- | --------------------------------------------------------------------- |
| Host     | `localhost`                      | The same computer on which the client is running.                     |
| Port     | `5432`                           | PostgreSQL's default TCP port.                                        |
| Username | `postgres`                       | The default administrative role commonly created during installation. |
| Password | The password chosen during setup | Authenticates the role.                                               |
| Database | `postgres`                       | A default database commonly available for an initial connection.      |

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
