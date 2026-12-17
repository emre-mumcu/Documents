# WebSockets

WebSocket is a protocol that provides two-way (full-duplex) communication over a single TCP connection, so that data can be transferred in both directions at any time. Although WebSocket runs over TCP, it differs from other TCP-based full-duplex protocols because it runs over the standard HTTP/HTTPS ports (80/443). WebSocket is primarily designed for server-browser communication and addresses limitations of HTTP/1.1, primarily its inability to perform out-of-order request processing and its lack of support for server-initiated transactions (server push).

A WebSocket connection is established by a handshake between the client and the server, whereby both agree to upgrade from HTTP to WebSocket (`Upgrade: websocket` header, `101 Switching Protocols` response). Although the handshake itself uses HTTP, subsequent traffic does not conform to HTTP. The client and server are free to choose any format for data exchange, including text, binary, compressed or encrypted data. URLs use the `ws://` and `wss://` (TLS) schemes.

> For most real-time scenarios in ASP.NET Core, [SignalR](https://learn.microsoft.com/en-us/aspnet/core/signalr/introduction) is recommended. It uses WebSockets when available, falls back to other transports, and handles reconnection, groups and serialization.

## ASP.NET Core WebSocket Endpoint

```cs
using System.Net.WebSockets;
using System.Text;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.UseWebSockets(new WebSocketOptions
{
    KeepAliveInterval = TimeSpan.FromMinutes(2)
});

app.Map("/ws", async context =>
{
    if (!context.WebSockets.IsWebSocketRequest)
    {
        context.Response.StatusCode = StatusCodes.Status400BadRequest;
        return;
    }

    using WebSocket webSocket = await context.WebSockets.AcceptWebSocketAsync();
    await Echo(webSocket);
});

app.Run();

// Sends every received message back to the client
static async Task Echo(WebSocket webSocket)
{
    var buffer = new byte[4 * 1024];
    var result = await webSocket.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);

    while (!result.CloseStatus.HasValue)
    {
        await webSocket.SendAsync(
            new ArraySegment<byte>(buffer, 0, result.Count),
            result.MessageType,
            result.EndOfMessage,
            CancellationToken.None);

        result = await webSocket.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);
    }

    await webSocket.CloseAsync(result.CloseStatus.Value, result.CloseStatusDescription, CancellationToken.None);
}
```

## JavaScript Client

```js
const socket = new WebSocket("wss://localhost:5001/ws");

socket.addEventListener("open", () => socket.send("Hello Server"));
socket.addEventListener("message", (event) => console.log("Received:", event.data));
socket.addEventListener("close", (event) => console.log("Closed:", event.code));
```

## Reverse Proxy (Nginx)

When the app runs behind Nginx, the `Upgrade` and `Connection` headers must be forwarded (see [Publish ASP.NET Core](../Linux/Publish-ASPNET-Core.md)):

```nginx
location /ws {
    proxy_pass         http://127.0.0.1:5000;
    proxy_http_version 1.1;
    proxy_set_header   Upgrade $http_upgrade;
    proxy_set_header   Connection "upgrade";
    proxy_set_header   Host $host;
    proxy_read_timeout 3600s;
}
```

Some load balancers and web application firewalls also require WebSocket support to be enabled explicitly for the service.

## References

* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/websockets
* https://developer.mozilla.org/en-US/docs/Web/API/WebSocket
* https://datatracker.ietf.org/doc/html/rfc6455
