# Release v137.0.2

## Explain shortcut ownership without exposing command lines

**Regression:** Keep ownership recognition possible after the pinned app was uninstalled.

Metadata includes an ownership reason and whether the app path is pinned. Both metadata and removal require the expected launcher, shell and exact reconstructed argument list; an inaccessible link is never a positive match.

[Executable case 2](../tests/scenarios/137-shortcut-identity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 137 -CaseNumber 2
```
