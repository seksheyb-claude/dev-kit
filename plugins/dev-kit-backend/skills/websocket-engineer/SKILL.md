---
name: websocket-engineer
description: Use when building real-time features over WebSockets, Socket.IO or server-sent events — reconnection, rooms, presence, authentication, scaling across instances.
license: MIT
---

# WebSocket Engineer

The outcome is real-time delivery that survives disconnects and more than one instance. If only the server pushes, consider server-sent events first; on HTTP/1.1 a browser allows 6 such connections per domain.

## Traps

- A reconnect loses whatever was sent while disconnected. Either persist messages and let the client ask from its last id, or use Socket.IO connection state recovery and still handle `socket.recovered === false`.
- Connection state recovery does not work with the Redis pub/sub adapter. The Redis Streams and MongoDB adapters support it.
- Socket.IO with HTTP long-polling enabled needs sticky sessions, with any adapter.
- The Socket.IO client buffers events emitted while disconnected and sends them on reconnect; an application queue on top can send them twice.
- After a server-side `socket.disconnect()` (reason `io server disconnect`) the client does not reconnect by itself.
- Authentication at connect time does not expire with the token. Close or re-check long-lived connections, authorise each room join, and check `Origin`: CORS does not apply to a plain WebSocket upgrade.
- Message size limits differ: `ws` accepts 100 MiB by default (`maxPayload`), Socket.IO 1 MB (`maxHttpBufferSize`). Set one.
- A slow consumer grows the send buffer. Check `bufferedAmount` and drop or disconnect.
- Proxies and load balancers close idle connections; keep the heartbeat shorter than their idle timeout.
