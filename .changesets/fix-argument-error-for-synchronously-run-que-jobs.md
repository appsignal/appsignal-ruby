---
bump: patch
type: fix
---

Fix an `ArgumentError` raised when a Que job runs synchronously, through `Job.run` or the `run_synchronously` setting, while AppSignal is active. This affected Que 1 and 2 on Ruby 3.0 and newer. Que 0.x and Ruby 2.7 were not affected.
