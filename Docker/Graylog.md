# Graylog

Graylog is a centralized logging solution that allows users to aggregate and search logs. It provides a powerful query language, a processing pipeline for data transformation, alerting abilities, and much more. It is fully extensible through a REST API.

Graylog 7.x needs two backing services:

| Service | Purpose | Notes |
|---|---|---|
| MongoDB | Configuration / metadata | `mongo:8.0` (Graylog 7 requires MongoDB 7.0+) |
| Search backend | Log storage and search | **Graylog Data Node** (recommended) or **OpenSearch 2.19**. Elasticsearch and OpenSearch 1.x are legacy. |

> Graylog Data Node / OpenSearch need `vm.max_map_count=262144` on the Docker host (Linux / WSL2):
>
> ```bash
> echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
> sudo sysctl -p
> ```
>
> On Docker Desktop (WSL2 backend) run `wsl -d docker-desktop sysctl -w vm.max_map_count=262144` from PowerShell.

## Compose Files in This Repository

| File | Setup |
|---|---|
| [docker-compose.yml](graylog/docker-compose.yml) | **Recommended.** MongoDB + Data Node + Graylog, based on the official example. |
| [docker-compose.opensearch.yml](graylog/docker-compose.opensearch.yml) | MongoDB + self-managed OpenSearch (security disabled) + Graylog, for local tests. |
| [.env.example](graylog/.env.example) | Template of the `.env` file used by both. |

Both files read the secrets from a `.env` file in the same folder. Copy the template and fill in the values; `.env` is excluded by `.gitignore` and must never be committed:

```bash
cd Docker/graylog
cp .env.example .env
```

```ini
# At least 64 characters, used for password encryption/salting.
# The same value is used by Graylog and the Data Node.
# Generate:  openssl rand -hex 32   or   pwgen -N 1 -s 96
GRAYLOG_PASSWORD_SECRET=<long-random-secret>

# SHA-256 hash of the "admin" user's password (see "Creating a SHA256 Password Hash")
GRAYLOG_ROOT_PASSWORD_SHA2=<sha256-hash>
```

> The published ports are bound to `127.0.0.1`. To receive logs from other machines, remove `127.0.0.1:` from the required input ports only. Docker publishes ports past `ufw`, so never do this for MongoDB and OpenSearch.

> With the Data Node setup Graylog first starts with a **preflight UI**. The temporary login credentials are written to the Graylog log: `docker compose logs graylog`.

## Running with Docker Compose

By default, `docker compose` only looks for `compose.yaml` / `docker-compose.yml` (and `docker-compose.override.yml`). Files with other names must be specified with `-f` (`--file`). The project name is set with `-p` and is a global option, so it comes **before** the subcommand.

```bash
# Validate compose file
docker compose config

# Start in the background (docker-compose.yml, Data Node)
docker compose -p graylog up -d

# Start the OpenSearch variant
docker compose -p graylog -f docker-compose.opensearch.yml up -d

# Stack files (later files override earlier ones)
docker compose -f base.yaml -f override.yaml up -d

# Status
docker compose -p graylog ps

# Logs (initial preflight credentials are printed here)
docker compose -p graylog logs graylog
docker compose -p graylog logs -f

# Restart / stop
docker compose -p graylog restart
docker compose -p graylog down

# Stop and delete volumes (all data is lost)
docker compose -p graylog down -v
```

Graylog web interface: <http://localhost:9000>

## Running with `docker run` (OpenSearch)

```bash
docker network create graylog

docker run -d --name mongodb --network graylog mongo:8.0

docker run -d --name opensearch --network graylog \
  -e "discovery.type=single-node" \
  -e "OPENSEARCH_JAVA_OPTS=-Xms1g -Xmx1g" \
  -e "plugins.security.disabled=true" \
  -e "OPENSEARCH_INITIAL_ADMIN_PASSWORD=<StrongPassw0rd!>" \
  opensearchproject/opensearch:2.19.9

docker run -d --name graylog --network graylog \
  -e GRAYLOG_HTTP_EXTERNAL_URI=http://localhost:9000/ \
  -e GRAYLOG_PASSWORD_SECRET=<long-random-secret> \
  -e GRAYLOG_ROOT_PASSWORD_SHA2=<sha256-hash> \
  -e GRAYLOG_MONGODB_URI=mongodb://mongodb:27017/graylog \
  -e GRAYLOG_ELASTICSEARCH_HOSTS=http://opensearch:9200 \
  -p 127.0.0.1:9000:9000 -p 127.0.0.1:12201:12201/udp -p 127.0.0.1:1514:1514/udp \
  graylog/graylog:7.2
```

> In PowerShell replace the line continuation character `\` with a backtick `` ` ``.

## Creating a SHA256 Password Hash

```bash
# Linux / macOS
echo -n "MySecretPassword" | sha256sum            # Linux
echo -n "MySecretPassword" | shasum -a 256        # macOS
```

```powershell
# Windows PowerShell
$password = "MySecretPassword"
$bytes = [System.Text.Encoding]::UTF8.GetBytes($password)
$hash  = [System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
($hash | ForEach-Object { $_.ToString("x2") }) -join ""
```

Example: `admin` → `8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918` (only for local testing).

## References

- [Graylog Docker installation](https://go2docs.graylog.org/current/downloading_and_installing_graylog/docker_installation.htm)
- [Graylog docker-compose examples (GitHub)](https://github.com/Graylog2/docker-compose)
- [graylog/graylog on Docker Hub](https://hub.docker.com/r/graylog/graylog)
