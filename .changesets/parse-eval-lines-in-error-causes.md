---
bump: patch
type: fix
---

Fix the first backtrace line of an error cause raised in code run by `eval`, such as a method defined with a `class_eval` string. The line now points at the file and line that called `eval`, and is only shown as application code when that file is.
