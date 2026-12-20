# Release v1.3.17

`Get-RepositoryHealth.ps1` now reports the configured `origin` and `upstream`
remote URLs and classifies provenance as `origin_and_upstream`, `origin_only`,
or `unavailable`, while retaining graceful behavior in shallow/CI checkouts.
