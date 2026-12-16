---
bump: minor
type: change
---

Report the error raised in a Rails template instead of the `ActionView::Template::Error` that wraps it, with `wrapped_by` set to `ActionView::Template::Error`. When Rails is loaded, AppSignal unwraps the error classes Rails itself unwraps, those in `ActionDispatch::ExceptionWrapper.wrapper_exceptions` when AppSignal starts. Errors raised in templates now group by their own class, so they move from the `ActionView::Template::Error` incident to new incidents, and an `ignore_errors` entry for `ActionView::Template::Error` no longer matches them. An error raised in a template is also no longer reported twice when its cause is reported before the `ActionView::Template::Error`.
