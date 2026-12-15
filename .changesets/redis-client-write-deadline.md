---
bump: patch
type: fix
---

Fix an `ArgumentError` when instrumenting redis-client 0.32 or newer. That release calls `write` with a deadline as well as the command, and the Redis client integration only accepted the command, which stopped Sidekiq from starting.
