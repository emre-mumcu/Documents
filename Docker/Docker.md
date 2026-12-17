# Docker

Docker is an open platform for developing, shipping, and running applications. It packages an application together with its dependencies so that it works the same way in any environment.

* **Image:** An executable package of software that includes everything needed to run an application.
* **Container:** A runnable instance of an image.
* **Volume:** Persistent storage managed by Docker, independent of the container lifecycle.

Related documents:

* Install Docker Engine on Ubuntu: [Linux/Ubuntu/Docker.md](../Linux/Ubuntu/Docker.md)
* PostgreSQL & pgAdmin: [PostgreSQL.md](PostgreSQL.md), migration with pgloader: [PgLoader.md](PgLoader.md)
* Redis: [Redis.md](Redis.md)
* Oracle Database: [Oracle Database](Oracle-Database.md)
* Graylog: [Graylog.md](Graylog.md)

> The passwords in the examples are placeholders. Replace `<password>` with a strong password and never use the same values in production.

## Docker Commands

```bash
# Containers
docker ps                       # running containers
docker ps -a                    # all containers
docker start|stop|restart <container>
docker rm <container>           # remove (add -f to stop and remove)
docker logs -f <container>      # follow logs
docker exec -it <container> bash   # open a shell (use sh on Alpine images)
docker inspect <container>
docker stats                    # live resource usage

# Images
docker images
docker pull <image>:<tag>
docker rmi <image>

# Volumes and networks
docker volume ls
docker volume create <name>
docker network ls
docker network create <name>

# Copy files between host and container
docker cp file.ext <container>:/path/in/container
docker cp <container>:/path/in/container/file.ext ./file.ext

# Get the container IP address
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' <container>

# Change the restart policy of an existing container
docker update --restart=unless-stopped <container>

# Cleanup: remove stopped containers, unused networks, dangling images and build cache
docker system prune
docker system df
```

### Common docker run Parameters

| Parameter | Description |
| --- | --- |
| `-d` | Run in the background (detached). |
| `-it` | Interactive terminal. |
| `--name <name>` | Container name. |
| `-p <hostPort>:<containerPort>` | Publish a port. Use `127.0.0.1:<hostPort>:<containerPort>` to bind only to localhost. |
| `-e KEY=value` | Environment variable. |
| `-v <volume or hostPath>:<containerPath>` | Mount a volume or a host folder. |
| `--restart always\|unless-stopped\|on-failure` | Restart policy. |
| `--network <name>` | Attach to a network. |
| `--platform linux/amd64` | Run an image built for another architecture (e.g. on Apple Silicon). |

To connect from a container to a service running on the host (or published by another container), use `host.docker.internal` as the host name (Docker Desktop; on Linux add `--add-host=host.docker.internal:host-gateway`).

### Docker Compose

Compose v2 is part of the Docker CLI (`docker compose`); the old standalone `docker-compose` (v1) is deprecated.

```bash
docker compose up -d                       # uses compose.yaml / docker-compose.yml in the current folder
docker compose -f myfile.yaml up -d        # custom file name
docker compose -p project-name -f myfile.yaml up -d
docker compose -f base.yaml -f override.yaml up -d   # later files override earlier ones
docker compose -f myfile.yaml config       # validate and show the merged configuration
docker compose ps
docker compose logs -f [service]
docker compose restart
docker compose down                        # add -v to also remove named volumes
```

## Sample Containers

### Rocky Linux

```bash
docker run -it -d --name rlinux rockylinux/rockylinux:9
docker exec -it --user root rlinux /bin/bash

# Inside the container
dnf install httpd -y
httpd                 # start httpd
curl localhost        # check that the server is running
```

### SQL Server

SQL Server images are available for `linux/amd64` only. On Apple Silicon enable "Use Rosetta for x86_64/amd64 emulation" in Docker Desktop and add `--platform linux/amd64`.

PowerShell:

```powershell
docker run `
     -e "ACCEPT_EULA=Y" `
     -e "MSSQL_SA_PASSWORD=<password>" `
     -e "MSSQL_COLLATION=Turkish_CI_AS" `
     -p 14333:1433 `
     --name mssqlserver `
     --hostname mssqlserver `
     --restart unless-stopped `
     -v C:\docker\sql\data:/var/opt/mssql/data `
     -v C:\docker\sql\log:/var/opt/mssql/log `
     -v C:\docker\sql\backup:/var/opt/mssql/backup `
     -d mcr.microsoft.com/mssql/server:2025-latest
```

macOS / Linux:

```bash
docker run \
     -e "ACCEPT_EULA=Y" \
     -e "MSSQL_SA_PASSWORD=<password>" \
     -e "MSSQL_COLLATION=Turkish_CI_AS" \
     -p 14333:1433 \
     --name mssqlserver \
     --hostname mssqlserver \
     --restart unless-stopped \
     -v $HOME/docker/sql/data:/var/opt/mssql/data \
     -v $HOME/docker/sql/log:/var/opt/mssql/log \
     -v $HOME/docker/sql/backup:/var/opt/mssql/backup \
     -d mcr.microsoft.com/mssql/server:2025-latest
```

* Without `MSSQL_PID` the container runs the free Developer edition (not for production). Older versions: `2022-latest`, `2019-latest`.
* The SA password must be at least 8 characters and contain characters from three of these sets: uppercase, lowercase, digits, symbols. Otherwise the container stops right after starting (check with `docker logs mssqlserver`).
* Connection string from the host: `Server=localhost,14333;User Id=sa;Password=<password>;TrustServerCertificate=True`.

```bash
# Change the sa password (SQL Server 2022 and later images use mssql-tools18; -C trusts the server certificate)
docker exec -it mssqlserver /opt/mssql-tools18/bin/sqlcmd -C \
   -S localhost -U sa -P "<old-password>" \
   -Q "ALTER LOGIN sa WITH PASSWORD='<new-password>'"

# Create a folder in the container
docker exec -it mssqlserver mkdir /var/opt/mssql/backup/import

# Copy database files from the container to the host
docker cp mssqlserver:/var/opt/mssql/data/MyDB.mdf ./MyDB.mdf
docker cp mssqlserver:/var/opt/mssql/data/MyDB_log.ldf ./MyDB_log.ldf

# Copy files from the host to the container
docker cp ./MyDB.mdf mssqlserver:/var/opt/mssql/data
```

### MariaDB

```bash
docker run -d --restart=unless-stopped --name mariadb -p 3306:3306 \
    -e MARIADB_ROOT_PASSWORD=<password> \
    -v maria_data:/var/lib/mysql \
    mariadb:latest

docker exec -it mariadb mariadb --user root -p
```

### Portainer (Web UI for Docker)

```bash
docker volume create portainer_data

docker run -d \
  --name portainer \
  --restart unless-stopped \
  -p 9443:9443 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:latest
```

Open `https://<host-ip>:9443`. Alternatives: [Dockge](https://github.com/louislam/dockge) (focused on Docker Compose stacks).

## References

* https://docs.docker.com/reference/cli/docker/
* https://docs.docker.com/compose/
* https://learn.microsoft.com/en-us/sql/linux/install-upgrade/quickstart-install-docker
* https://hub.docker.com/_/mariadb
* https://docs.portainer.io/
