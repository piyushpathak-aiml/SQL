# SQL Learning Repository

A structured collection of SQL concepts, PostgreSQL queries, practice exercises, and hands-on projects developed while learning relational databases and data analysis.

All runnable SQL examples and project scripts in this repository use **PostgreSQL**.

## Note on Learning Materials

Files named `Notes.md` are AI-generated study materials prepared for personal learning and reference. They are intended to support concept understanding and revision, rather than represent original work or demonstrate independent technical authorship.

## Topics Covered

- Database fundamentals, schemas, tables, data types, and constraints
- SQL command categories and database operations
- Data querying, filtering, sorting, and aggregation
- SQL functions, expressions, and NULL handling
- Joins, subqueries, and set operators
- Common Table Expressions (CTEs) and window functions
- Views, materialized views, functions, and stored procedures
- Temporary tables, triggers, and scheduled-task concepts
- Data cleaning and exploratory data analysis (EDA)

## Learning Resources

**Primary Resource**  
[Data with Jay — Modern SQL Full Course: Beginner to Expert (PostgreSQL)](https://www.youtube.com/watch?v=U4qvLA1QwEE)  
[Course materials and exercises](https://github.com/Jay61616/SQL-speedrun)

**Supplementary Resource**  
[Alex The Analyst — Learn SQL Beginner to Advanced in Under 4 Hours](https://www.youtube.com/watch?v=OT1RErkfLNQ)  
Selected lessons and projects are used to cover additional topics. MySQL examples are adapted to PostgreSQL before being added to this repository.

## Projects

### Retail and E-commerce Analytics

A PostgreSQL database project covering schema and table creation, sample data, analytical queries, and practice exercises using a retail and e-commerce dataset.

### World Layoffs Analysis

A two-part data analysis project using a layoffs dataset:

- **Data Cleaning:** staging data, identifying duplicates, standardising values, handling missing data, and validating the cleaned dataset.
- **Exploratory Data Analysis:** analysing layoffs by company, industry, country, date, and other dimensions using SQL queries and analytical functions.

## Tools

- [PostgreSQL](https://www.postgresql.org/)
- [DBeaver](https://dbeaver.io/)

## Repository Structure

The repository is organised by topic, with practical projects grouped separately:

- `01-Database-Fundamentals/` — database concepts, setup, schemas, data types, and table design
- `02-SQL-Commands/` — SQL command categories and database operations
- `03-Data-Querying/` — SELECT statements, filtering, and ordering
- `04-Data-Aggregation/` — aggregate functions, GROUP BY, and HAVING
- `05-SQL-Functions-And-Expressions/` — NULL handling, conditional logic, and built-in functions
- `06-Combining-Data/` — subqueries, joins, and set operators
- `07-Advanced-SQL/` — CTEs, window functions, and temporary tables
- `08-Database-Objects-And-Programming/` — views, functions, procedures, triggers, and scheduled tasks
- `09-Projects/` — practical SQL projects and analysis

Refer to [architecture.md](architecture.md) for the complete folder and file map.

## Usage

Use a PostgreSQL database to run the `.sql` scripts. Follow the setup and execution order documented inside each project before running its analysis queries.
