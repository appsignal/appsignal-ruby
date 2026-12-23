---
bump: patch
type: fix
---

Report jobs enqueued with the `sidekiq-delay_extensions` gem under the class and method they call, such as `UserMailer.welcome`, instead of grouping them all under `Sidekiq::DelayExtensions::DelayedClass#perform`.
