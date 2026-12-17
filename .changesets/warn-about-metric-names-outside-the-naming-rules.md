---
bump: patch
type: change
---

Log a warning when a metric name does not follow AppSignal's metric naming rules: up to 240 lowercase letters, digits, dots and underscores, starting with a letter. `Appsignal.set_gauge`, `Appsignal.increment_counter` and `Appsignal.add_distribution_value` log it once for each such name, and still send the metric. A metric name that is `nil` or that cannot be converted to a string is now logged and dropped, instead of being sent under an empty name or raising an error.
