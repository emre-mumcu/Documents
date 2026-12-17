# Redis in Docker

> **Redis 8 and Redis Stack:** Since Redis 8, the Redis Open Source distribution (`redis` image) includes the former Redis Stack capabilities (JSON, Query Engine/Search, Time Series and probabilistic data structures). The `redis/redis-stack` and `redis/redis-stack-server` images are legacy; use `redis:8` (or later) for new setups and run Redis Insight as a separate container.

## Redis (Open Source 8+)

```bash
docker run -d --name redis --restart unless-stopped -p 6379:6379 -v redis_data:/data redis:latest
```

## Redis Insight (Web UI)

```bash
docker run -d --name redisinsight --restart unless-stopped -p 5540:5540 redis/redisinsight:latest
```

Open `http://localhost:5540` and add the database (`host.docker.internal:6379` when Redis runs in another container on Docker Desktop).

## Redis Stack (Legacy Images)

### redis/redis-stack

Contains both the Redis Stack server and Redis Insight. Best for local development because you can use the embedded Redis Insight (port 8001) to visualize your data.

```bash
docker run -d --name redis-stack -p 6379:6379 -p 8001:8001 redis/redis-stack:latest
```

### redis/redis-stack-server

Provides the Redis Stack server only.

```bash
docker run -d --name redis-stack-server -p 6379:6379 redis/redis-stack-server:latest
```

## Connect with redis-cli

If you don't have `redis-cli` installed locally, you can run it from the container:

```bash
docker exec -it redis redis-cli
```

## Persistence

Mount a volume or a host folder to `/data`:

```bash
docker run -d --name redis -p 6379:6379 -v /local-data/:/data redis:latest
```

## Ports

To expose Redis on a different port, change the left side of the `-p` argument. This command exposes Redis on port 10001 and the Redis Stack Insight UI on port 13333:

```bash
docker run -p 10001:6379 -p 13333:8001 redis/redis-stack:latest
```

## Configuration

To start Redis with a local configuration file, mount it and pass it as the first argument:

```bash
docker run -d -v "$(pwd)/redis.conf:/usr/local/etc/redis/redis.conf" -p 6379:6379 redis:latest redis-server /usr/local/etc/redis/redis.conf
```

Arguments can also be passed directly:

```bash
# Require a password
docker run -d -p 6379:6379 redis:latest redis-server --requirepass <password>

# Persistence: RDB snapshot every 60 s if at least 1000 keys changed + append-only file
docker run -d -p 6379:6379 redis:latest redis-server --save 60 1000 --appendonly yes
```

The legacy Redis Stack images accept the following environment variables instead:

* `REDIS_ARGS`: extra arguments for Redis
* `REDISEARCH_ARGS`: arguments for the search and query features (RediSearch)
* `REDISJSON_ARGS`: arguments for JSON (RedisJSON)
* `REDISTIMESERIES_ARGS`: arguments for time series (RedisTimeSeries)
* `REDISBLOOM_ARGS`: arguments for probabilistic data structures (RedisBloom)

```bash
docker run -e REDIS_ARGS="--requirepass <password>" redis/redis-stack:latest
docker run -e REDIS_ARGS="--save 60 1000 --appendonly yes" redis/redis-stack:latest
docker run -e REDISTIMESERIES_ARGS="RETENTION_POLICY=20" redis/redis-stack:latest
```

## Redis Security

Redis is designed to be accessed by trusted clients inside trusted environments. It is usually not a good idea to expose the Redis instance directly to the internet or to an environment where untrusted clients can access the Redis TCP port or UNIX socket.

Access to the Redis port should be denied to everybody but trusted clients in the network. On a single server directly exposed to the internet, the Redis port should be firewalled; clients can still access Redis using the loopback interface. With Docker, publish the port only on localhost: `-p 127.0.0.1:6379:6379`.

To bind Redis to a single interface, add the following line to `redis.conf`:

```text
bind 127.0.0.1
```

Failing to protect the Redis port can have a big security impact. For instance, a single `FLUSHALL` command can be used by an attacker to delete the whole data set.

Since version 3.2.0, Redis enters **protected mode** when it is executed with the default configuration (binding all interfaces) and without any password. In this mode, Redis only replies to queries from the loopback interfaces and replies to other clients with an error. The official Docker image disables protected mode, so a password or a firewall is required.

### Authentication

Redis provides two ways to authenticate clients:

* **ACL (Access Control Lists, Redis 6+, recommended):** Named users with fine-grained permissions.
* **requirepass (legacy):** A single password in `redis.conf`, used by all clients. It now sets the password of the `default` user.

When authentication is enabled, Redis refuses any query by unauthenticated clients. A client authenticates by sending the `AUTH` command. Since Redis is very fast, many passwords per second can be tested by an attacker, so use a long password. The `AUTH` command is sent unencrypted unless TLS is enabled, so it does not protect against an attacker that can eavesdrop on the network.

```text
AUTH <password>               # legacy form, authenticates as the "default" user
AUTH <username> <password>    # Redis 6+

ACL SETUSER alice on >secret ~cached:* +get +set
ACL LIST
ACL WHOAMI
```

It is also possible to rename or disable dangerous commands in `redis.conf` (prefer ACLs on Redis 6+):

```text
# Rename a command
rename-command CONFIG b840fc02d524045429941cc15f59e41cb7be6c52

# Completely disable a command by renaming it to the empty string
rename-command CONFIG ""
```

## ASP.NET Core Sample

```bash
dotnet add package StackExchange.Redis
# Optional: Redis Stack / Redis 8 commands (JSON, Search, TimeSeries, Bloom ...)
dotnet add package NRedisStack
```

Register a single `ConnectionMultiplexer` for the whole application (it is thread-safe and designed to be shared):

```cs
using StackExchange.Redis;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<IConnectionMultiplexer>(
    ConnectionMultiplexer.Connect(builder.Configuration.GetConnectionString("Redis") ?? "localhost:6379"));
```

Use it in a controller:

```cs
using Microsoft.AspNetCore.Mvc;
using NRedisStack;
using NRedisStack.RedisStackCommands;
using StackExchange.Redis;

public class HomeController(IConnectionMultiplexer redis) : Controller
{
    public IActionResult Index()
    {
        IDatabase db = redis.GetDatabase();

        // Strings
        db.StringSet("foo", "bar");
        Console.WriteLine(db.StringGet("foo")); // bar

        // Hashes
        db.HashSet("user-session:123",
        [
            new HashEntry("name", "John"),
            new HashEntry("surname", "Smith"),
            new HashEntry("company", "Redis"),
            new HashEntry("age", "29"),
        ]);

        var hashFields = db.HashGetAll("user-session:123");
        Console.WriteLine(string.Join("; ", hashFields));
        // name: John; surname: Smith; company: Redis; age: 29

        // NRedisStack command groups
        IJsonCommands json = db.JSON();
        ISearchCommands ft = db.FT();
        ITimeSeriesCommands ts = db.TS();
        IBloomCommands bf = db.BF();
        ICuckooCommands cf = db.CF();
        ICmsCommands cms = db.CMS();
        ITopKCommands topk = db.TOPK();
        ITdigestCommands tdigest = db.TDIGEST();

        return View();
    }
}
```

Connecting with a user, password and TLS:

```cs
var options = new ConfigurationOptions
{
    EndPoints = { { "my-redis.example.com", 6379 } },
    User = "default",
    Password = "<password>",
    Ssl = true,
    SslProtocols = System.Security.Authentication.SslProtocols.Tls12 | System.Security.Authentication.SslProtocols.Tls13
};

// Client certificate (if required by the server). X509CertificateLoader requires .NET 9+
// (using System.Security.Cryptography.X509Certificates;)
options.CertificateSelection += delegate { return X509CertificateLoader.LoadPkcs12FromFile("redis.pfx", "<pfx-password>"); };

ConnectionMultiplexer muxer = ConnectionMultiplexer.Connect(options);
```

Connecting to a cluster:

```cs
var options = new ConfigurationOptions
{
    EndPoints = { { "localhost", 16379 }, { "localhost", 16380 } }
};

ConnectionMultiplexer cluster = ConnectionMultiplexer.Connect(options);
```

For caching only, `Microsoft.Extensions.Caching.StackExchangeRedis` (`AddStackExchangeRedisCache`) provides an `IDistributedCache` implementation.

## References

* https://redis.io/docs/latest/operate/oss_and_stack/
* https://redis.io/docs/latest/develop/clients/dotnet/
* https://redis.io/docs/latest/operate/oss_and_stack/management/security/
* https://redis.io/docs/latest/operate/oss_and_stack/management/security/acl/
* https://hub.docker.com/_/redis
* https://hub.docker.com/r/redis/redisinsight
