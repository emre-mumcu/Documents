# SQL | DDL, DQL, DML, DCL and TCL Commands

SQL commands are grouped into five categories:

| Category | Purpose | Commands |
| --- | --- | --- |
| **DDL** – Data Definition Language | Defines the structure of database objects | `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`, `COMMENT` |
| **DQL** – Data Query Language | Reads data | `SELECT` |
| **DML** – Data Manipulation Language | Adds, changes and deletes rows | `INSERT`, `UPDATE`, `DELETE`, `MERGE` |
| **DCL** – Data Control Language | Manages permissions | `GRANT`, `REVOKE`, `DENY` (SQL Server) |
| **TCL** – Transaction Control Language | Manages transactions | `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`, `SET TRANSACTION` |

The examples use PostgreSQL syntax; differences of other databases are noted.

## DDL (Data Definition Language)

```sql
CREATE TABLE customers (
    id      integer PRIMARY KEY,
    name    varchar(100) NOT NULL,
    email   varchar(200) UNIQUE
);

CREATE TABLE orders (
    id          integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers (id),
    total       numeric(10, 2) NOT NULL,
    created_at  date NOT NULL DEFAULT CURRENT_DATE
);

CREATE INDEX ix_orders_customer_id ON orders (customer_id);

ALTER TABLE customers ADD COLUMN phone varchar(20);   -- SQL Server / Oracle: ADD phone ...
ALTER TABLE customers RENAME COLUMN phone TO mobile;  -- SQL Server: EXEC sp_rename ...
COMMENT ON TABLE customers IS 'Registered customers'; -- PostgreSQL, Oracle, DB2

TRUNCATE TABLE orders;   -- removes all rows, keeps the table
DROP TABLE orders;       -- removes the table and its data
```

| | `DELETE` | `TRUNCATE` | `DROP` |
| --- | --- | --- | --- |
| Category | DML | DDL | DDL |
| Removes | Rows matching `WHERE` | All rows | Rows and the table itself |
| Rollback | Yes | PostgreSQL and SQL Server: yes. Oracle and MySQL: no (implicit commit) | Same as `TRUNCATE` |
| Fires `DELETE` triggers | Yes | No | No |

## DQL (Data Query Language)

```sql
SELECT   c.name, COUNT(*) AS order_count, SUM(o.total) AS total
FROM     customers c
JOIN     orders o ON o.customer_id = c.id
WHERE    o.created_at >= DATE '2026-01-01'
GROUP BY c.name
HAVING   SUM(o.total) > 100
ORDER BY total DESC;
```

The clauses are evaluated in this order: `FROM` / `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY`. That is why an alias defined in `SELECT` can be used in `ORDER BY` but not in `WHERE`.

## DML (Data Manipulation Language)

```sql
INSERT INTO customers (id, name, email) VALUES (1, 'Jane Doe', 'jane@example.com');

UPDATE customers SET email = 'jane.doe@example.com' WHERE id = 1;

DELETE FROM customers WHERE id = 1;
```

> `UPDATE` and `DELETE` without a `WHERE` clause affect **every row** of the table.

Some sources also list `CALL` (runs a stored procedure), `EXPLAIN PLAN` (shows the access path) and `LOCK TABLE` (concurrency control) in this group.

## DCL (Data Control Language)

```sql
GRANT SELECT, INSERT ON customers TO app_user;
REVOKE INSERT ON customers FROM app_user;
```

## TCL (Transaction Control Language)

A transaction groups several statements into a single unit: either all of them succeed or none of them is applied.

```sql
BEGIN;                              -- SQL Server: BEGIN TRANSACTION; Oracle: starts implicitly

UPDATE accounts SET balance = balance - 100 WHERE id = 1;
SAVEPOINT after_withdraw;           -- SQL Server: SAVE TRANSACTION after_withdraw
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

ROLLBACK TO SAVEPOINT after_withdraw;   -- undo only the statements after the savepoint
-- ROLLBACK;                            -- undo everything

COMMIT;                             -- make the changes permanent
```

## References

* [PostgreSQL SQL commands](https://www.postgresql.org/docs/current/sql-commands.html)
* [Transact-SQL statements](https://learn.microsoft.com/en-us/sql/t-sql/statements/statements)
* [SQL Server meta queries](SQL-Server.md)
