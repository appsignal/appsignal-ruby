---
bump: patch
type: fix
---

Fix an `ArgumentError` raised for requests that match no route in Padrino 0.19 apps. These requests get a 404 response again. Padrino 0.18 and older were not affected.
