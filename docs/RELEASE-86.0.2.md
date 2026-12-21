# Release v86.0.2

## Load structured startup arguments from launcher settings

**Regression:** Distinguish an omitted list from an explicitly empty one.

Use the optional ArgumentList array for arguments containing spaces, quotes or empty strings. A non-empty raw Arguments value conflicts with that array. Either explicit CLI argument mode overrides the configured mode. The existing schema and legacy files remain supported.

[Executable case 2](../tests/scenarios/086-argument-list.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 86 -CaseNumber 2
```
