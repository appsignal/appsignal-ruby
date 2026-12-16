---
bump: patch
type: fix
---

Fix the first backtrace line of an error cause being shown as application code when it is in a platform-specific gem, such as a gem built for JRuby (`appsignal-4.8.5-java`) or a precompiled native gem (`nokogiri-1.19.7-arm64-darwin`).
