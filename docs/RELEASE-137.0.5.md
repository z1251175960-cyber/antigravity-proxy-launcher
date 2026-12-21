# Release v137.0.5

## Explain shortcut ownership without exposing command lines

**Regression:** Reject a noncanonical pinned path with traversal components.

Metadata includes an ownership reason and whether the app path is pinned. Both metadata and removal require the expected launcher, shell and exact reconstructed argument list; an inaccessible link is never a positive match.

[Executable case 5](../tests/scenarios/137-shortcut-identity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 137 -CaseNumber 5
```
