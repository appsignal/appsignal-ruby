---
bump: patch
type: fix
---

Fix `Appsignal::Logger#silence` not being thread-safe. When calls from multiple threads overlapped, such as Rails silencing concurrent health check requests, the logger could stay silenced for the rest of the process' life. Silencing now only applies to the current thread or fiber.
