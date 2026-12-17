# pgloader

pgloader is an open-source database migration tool that loads data into PostgreSQL. It has two modes of operation:

* Load data from files, such as CSV or fixed-width format.
* Migrate a whole database to PostgreSQL. Supported sources include MySQL, MariaDB, SQLite and MS SQL Server.

In both cases, pgloader uses the PostgreSQL `COPY` protocol, which streams data very efficiently.

## Installation

```bash
# macOS
brew install pgloader

# Ubuntu / Debian
sudo apt install pgloader

# Docker
docker run --rm -it ghcr.io/dimitri/pgloader:latest pgloader --version
```

## Prepare the Target Database

pgloader does not create the target database. Create it first (example for the PostgreSQL container from [PostgreSQL.md](PostgreSQL.md)):

```bash
docker exec -it postgres psql -U postgres -c "CREATE DATABASE blog;"
```

## MySQL (MariaDB) to PostgreSQL

```bash
pgloader mysql://user:password@host:port/dbname postgresql://user:password@host:port/dbname

# Example
pgloader mysql://myuser:'<password>'@mysql.example.com:3306/Blog postgresql://postgres:'<password>'@127.0.0.1:5432/blog

# Test the connections without loading data
pgloader --dry-run --no-ssl-cert-verification SOURCE TARGET
```

* Quote passwords that contain special characters with single quotes, or URL-encode them (e.g. `@` → `%40`).
* Avoid passwords on the command line on shared machines (they appear in shell history and process lists); prefer a load command file with restricted permissions or the `PGPASSWORD` environment variable.
* By default the MySQL database name becomes a PostgreSQL schema with the same name.

### Using a Load Command File

```bash
pgloader my.load
```

Simple command file that also renames the schema:

```text
LOAD DATABASE
     FROM mysql://myuser:'<password>'@mysql.example.com:3306/Blog
     INTO postgresql://postgres:'<password>'@127.0.0.1:5432/blog

 ALTER SCHEMA 'blog' RENAME TO 'public';
```

Advanced example (from the pgloader documentation):

```text
LOAD DATABASE
     FROM      mysql://root@localhost/sakila
     INTO postgresql://localhost:54393/sakila

 WITH include drop, create tables, create indexes, reset sequences,
      workers = 8, concurrency = 1,
      multiple readers per thread, rows per range = 50000

  SET PostgreSQL PARAMETERS
      maintenance_work_mem to '128MB',
      work_mem to '12MB',
      search_path to 'sakila, public, "$user"'

  SET MySQL PARAMETERS
      net_read_timeout  = '120',
      net_write_timeout = '120'

 CAST type bigint when (= precision 20) to bigserial drop typemod,
      type date drop not null drop default using zero-dates-to-null,
      -- type tinyint to boolean using tinyint-to-boolean,
      type year to integer

 MATERIALIZE VIEWS film_list, staff_list

 -- INCLUDING ONLY TABLE NAMES MATCHING ~/film/, 'actor'
 -- EXCLUDING TABLE NAMES MATCHING ~<ory>
 -- DECODING TABLE NAMES MATCHING ~/messed/, ~/encoding/ AS utf8
 -- ALTER TABLE NAMES MATCHING 'film' RENAME TO 'films'
 -- ALTER TABLE NAMES MATCHING ~/_list$/ SET SCHEMA 'mv'

 ALTER TABLE NAMES MATCHING ~/_list$/, 'sales_by_store', ~/sales_by/
  SET SCHEMA 'mv'

 ALTER TABLE NAMES MATCHING 'film' RENAME TO 'films'
 ALTER TABLE NAMES MATCHING ~/./ SET (fillfactor='40')

 ALTER SCHEMA 'sakila' RENAME TO 'pagila'

 BEFORE LOAD DO
   $$ create schema if not exists pagila; $$,
   $$ create schema if not exists mv;     $$,
   $$ alter database sakila set search_path to pagila, mv, public; $$;
```

## References

* https://pgloader.io/
* https://pgloader.readthedocs.io/en/latest/ref/mysql.html
* https://github.com/dimitri/pgloader
