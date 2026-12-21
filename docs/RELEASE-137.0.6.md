# Release v137.0.6

## Explain shortcut ownership without exposing command lines

**Regression:** Require canonical Windows quoting rather than trimming arbitrary quotation marks.

Metadata includes an ownership reason and whether the app path is pinned. Both metadata and removal require the expected launcher, shell and exact reconstructed argument list; an inaccessible link is never a positive match.

[Executable case 6](../tests/scenarios/137-shortcut-identity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 137 -CaseNumber 6
```
