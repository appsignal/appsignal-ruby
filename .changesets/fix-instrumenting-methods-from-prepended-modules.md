---
bump: patch
type: fix
---

Fix method instrumentation with `appsignal_instrument_method` and `appsignal_instrument_class_method` for methods defined in a prepended module. These methods were not instrumented, or raised a `SystemStackError` when the module's method called `super`. Instrumenting them no longer prints a deprecation warning on Ruby 4.1.
