# Oracle Database in Docker

Oracle provides two free editions as container images on the [Oracle Container Registry](https://container-registry.oracle.com/):

| Edition | Image | Default PDB |
| --- | --- | --- |
| Oracle AI Database 26ai Free (formerly 23ai Free, successor of XE) | `container-registry.oracle.com/database/free:latest` | `FREEPDB1` |
| Oracle Database 21c Express Edition (XE) | `container-registry.oracle.com/database/express:latest` | `XEPDB1` |

New projects should prefer **Oracle Database Free**. The examples below use XE; for Free replace the image and `XEPDB1` → `FREEPDB1`, `XE` → `FREE`.

## Run Oracle XE

```bash
docker run -d --name oracle-xe -p 1521:1521 -e ORACLE_PWD=<password> container-registry.oracle.com/database/express:latest

# Oracle Database Free
docker run -d --name oracle-free -p 1521:1521 -e ORACLE_PWD=<password> container-registry.oracle.com/database/free:latest
```

The first start creates the database and takes several minutes. Wait until `docker logs -f oracle-xe` shows `DATABASE IS READY TO USE!`.

Connection parameters (container database root):

```text
host      : localhost
port      : 1521
username  : system (or sys as SYSDBA)
password  : <password>
SID       : XE
```

Optional parameters:

```bash
-p <host-port>:5500                      # Enterprise Manager Express
-e ORACLE_CHARACTERSET=<character set>   # default: AL32UTF8
-v <host mount point>:/opt/oracle/oradata
```

* `/opt/oracle/oradata` is the data volume for the database and the required database configuration files.
* `/opt/oracle/scripts/setup` contains shell or SQL scripts that are executed once after the database setup (creation) has been completed.
* `/opt/oracle/scripts/startup` contains shell or SQL scripts that are executed every time the container starts.

```bash
-v /host/docker/xe/oradata:/opt/oracle/oradata
-v /host/docker/xe/scripts/setup:/opt/oracle/scripts/setup
-v /host/docker/xe/scripts/startup:/opt/oracle/scripts/startup
```

The data volume `/opt/oracle/oradata` preserves the database's data and configuration files on the host file system in case the container is deleted. The directory must be writable by the user with UID `54321` (the `oracle` user within the container):

```bash
# Change the ownership of the directory to the oracle user
sudo chown 54321:54321 /host/docker/xe/oradata

# Or make the directory writable by everyone (less secure)
chmod 777 /host/docker/xe/oradata
```

Open a shell or SQL*Plus in the container:

```bash
docker exec -it --user=oracle oracle-xe bash
docker exec -it oracle-xe sqlplus sys/<password>@localhost:1521/XEPDB1 as sysdba
```

## CDB / PDB

Oracle 12c introduced the multitenant architecture. An Oracle database can be a multitenant **container database (CDB)**, which includes one or more **pluggable databases (PDBs)**. A PDB is a collection of schemas and objects that appears to applications and IDEs as a "normal" database. Since Oracle 21c, the multitenant architecture is the only supported architecture.

### Connecting to the CDB

Connecting to the root of a container database is the same as connecting to any previous database instance (SID `XE`).

### Connecting to a PDB

Direct connections to pluggable databases must be made using a **service name**. Each pluggable database automatically registers a service with the listener.

```text
host          : localhost
port          : 1521
service name  : XEPDB1
JDBC URL      : jdbc:oracle:thin:@localhost:1521/XEPDB1
```

### Useful Queries

```sql
-- Is the database a CDB? (YES / NO)
SELECT CDB FROM V$DATABASE;

-- All containers (root, seed and PDBs)
SELECT * FROM V$CONTAINERS;

-- PDBs and their status
SELECT * FROM CDB_PDBS;
SELECT * FROM DBA_PDBS;

-- Names of the pluggable databases
SELECT NAME, OPEN_MODE FROM V$PDBS WHERE CON_ID > 2;

-- Current container
SHOW CON_NAME;
```

### Creating Users

A user created in the CDB root is a **common user** and its name must start with `C##`:

```sql
CREATE USER c##test IDENTIFIED BY <password>;
```

A **local user** is created inside a PDB. Switch to the PDB and create the user:

```sql
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE USER test IDENTIFIED BY <password> CONTAINER = CURRENT;
GRANT CREATE SESSION TO test CONTAINER = CURRENT;
GRANT CONNECT, RESOURCE TO test;
ALTER USER test QUOTA UNLIMITED ON USERS;
```

Connect with the new user by using the PDB as the service name:

```text
host          : localhost
port          : 1521
username      : test
password      : <password>
service name  : XEPDB1
```

## References

* https://container-registry.oracle.com/ (Database → express / free)
* https://github.com/oracle/docker-images/tree/main/OracleDatabase/SingleInstance
* https://docs.oracle.com/en/database/oracle/oracle-database/21/multi/introduction-to-the-multitenant-architecture.html
