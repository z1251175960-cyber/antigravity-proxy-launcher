# Release v86.0.3

## Load structured startup arguments from launcher settings

**Regression:** Reject raw and structured values in the same settings document.

Use the optional ArgumentList array for arguments containing spaces, quotes or empty strings. A non-empty raw Arguments value conflicts with that array. Either explicit CLI argument mode overrides the configured mode. The existing schema and legacy files remain supported.

[Executable case 3](../tests/scenarios/086-argument-list.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 86 -CaseNumber 3
```
