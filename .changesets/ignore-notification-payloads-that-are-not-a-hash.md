---
bump: patch
type: fix
---

Fix a `NoMethodError` raised in the application when an `ActiveSupport::Notifications` event is instrumented with a payload that is not a Hash, such as an event object. This affected AppSignal for Ruby 5.0.0 and newer.
