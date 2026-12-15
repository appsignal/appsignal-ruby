---
bump: patch
type: fix
---

Fix an `ArgumentError` for every Redis command when using redis-client 0.32 or newer. redis-client 0.32 calls the connection's `write` method with a deadline as well as the command, which the redis-client integration did not accept. This stopped Sidekiq from starting.
