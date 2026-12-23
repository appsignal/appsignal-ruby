---
bump: patch
type: fix
---

Set the error status on collector mode spans whose operation failed: an `Appsignal.instrument` block that raised, an Active Support notification whose block raised, and a failed MongoDB query.
