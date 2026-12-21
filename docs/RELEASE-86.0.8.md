# Release v86.0.8

## Load structured startup arguments from launcher settings

**Change:** Report the configured argument mode and token count without the values.

Use the optional ArgumentList array for arguments containing spaces, quotes or empty strings. A non-empty raw Arguments value conflicts with that array. Either explicit CLI argument mode overrides the configured mode. The existing schema and legacy files remain supported.

[Executable case 8](../tests/scenarios/086-argument-list.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 86 -CaseNumber 8
```
