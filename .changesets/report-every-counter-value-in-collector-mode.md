---
bump: patch
type: fix
---

In collector mode, report every value of the counter metrics set with `Appsignal.increment_counter`, and of OpenTelemetry up-down counters. Before this change, the first value reported for each combination of counter and tags in a process was lost.
