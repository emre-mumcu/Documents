# PostgreSQL in Docker

## Run PostgreSQL

```bash
docker run -d --restart=unless-stopped --name postgres \
    -e POSTGRES_USER=postgres \
    -e POSTGRES_PASSWORD=<password> \
    -p 5432:5432 \
    -v postgres_data:/var/lib/postgresql \
    postgres:18
```

The official image listens on all interfaces (`listen_addresses='*'`) by default.

> **Volume path:** PostgreSQL 18+ images keep the data in a version-specific folder (`/var/lib/postgresql/18/docker`), so the volume is mounted to `/var/lib/postgresql`. For version 17 and below mount it to `/var/lib/postgresql/data` instead; otherwise the data is lost when the container is re-created.
>
> Pin the major version instead of using `latest`: a new major version can't read the data files of the previous one. Upgrade with a dump and restore (see below).

```bash
# Connect with psql
docker exec -it postgres psql -U postgres

# Open a shell in the container
docker exec -it postgres bash

# Check the listen address setting
docker exec -it postgres psql -U postgres -c "SHOW listen_addresses;"
```

## Run pgAdmin

```bash
docker run -d --restart=unless-stopped --name pgadmin -p 5050:80 \
    -e PGADMIN_DEFAULT_EMAIL=admin@example.com \
    -e PGADMIN_DEFAULT_PASSWORD=<password> \
    -v pgadmin_data:/var/lib/pgadmin \
    dpage/pgadmin4:latest
```

Open `http://localhost:5050`. To connect to a PostgreSQL instance running in another container use `host.docker.internal` as the host name (or put both containers on the same Docker network and use the container name).

## Backup with pg_dump

`pg_dump` generates a file with SQL commands that, when fed back to the server, recreates the database in the same state as it was at the time of the dump.

```bash
pg_dump [-h host] [-p port] [-U user] dbname > dumpfile.sql

# Custom (compressed) format, restorable with pg_restore
pg_dump -U postgres -Fc dbname > dumpfile.dump

# From a container to the host
docker exec postgres pg_dump -U postgres -Fc dbname > dumpfile.dump
```

* `pg_dump` output can generally be re-loaded into newer versions of PostgreSQL, whereas file-level backups and continuous archiving are extremely server-version-specific. `pg_dump` is also the only method that works when transferring a database to a different machine architecture.
* Dumps created by `pg_dump` are internally consistent: the dump represents a snapshot of the database at the time `pg_dump` began running. `pg_dump` does not block other operations on the database while it is working.
* The dumps are relative to `template0`. This means that any languages, procedures, etc. added via `template1` will also be dumped.

## Restoring a Dump

### Plain SQL Dumps (psql)

Text files created by `pg_dump` are intended to be read by `psql`. The database is not created by this command, so create it from `template0` first:

```bash
createdb -T template0 dbname
psql dbname < dumpfile.sql
```

* All users who own objects or were granted permissions on objects in the dumped database must already exist; otherwise the restore fails to recreate the objects with the original ownership and/or permissions.
* By default, `psql` continues after an SQL error. Set `ON_ERROR_STOP` to exit with status 3 on the first error:

    ```bash
    psql --set ON_ERROR_STOP=on dbname < dumpfile.sql
    ```

* To restore the whole dump as a single transaction (fully completed or fully rolled back), use `-1` / `--single-transaction`:

    ```bash
    psql --single-transaction dbname < dumpfile.sql
    ```

### Archive Dumps (pg_restore)

Example: restore the [DVD Rental sample database](https://neon.com/postgresql/getting-started/sample-database) (`dvdrental.tar`) into the container.

1. Find the container name:

    ```bash
    docker ps
    ```

2. Copy the dump into the container:

    ```bash
    docker cp </path/to/dump/in/host> <container_name>:<path_in_container>
    docker cp ~/Downloads/dvdrental.tar postgres:/tmp/dvdrental.tar
    ```

3. Create the database:

    ```bash
    docker exec -it postgres psql -U postgres -c "CREATE DATABASE dvdrental;"
    ```

4. Restore the database:

    ```bash
    docker exec -it postgres pg_restore -U postgres -d dvdrental /tmp/dvdrental.tar
    ```

To see where the volumes of a container are mounted:

```bash
docker inspect -f '{{ json .Mounts }}' postgres
```

## References

* https://hub.docker.com/_/postgres
* https://www.postgresql.org/docs/current/backup-dump.html
* https://www.pgadmin.org/docs/pgadmin4/latest/container_deployment.html
