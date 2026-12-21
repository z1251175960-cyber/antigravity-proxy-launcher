# Release v94.0.8

## Classify file, parsing and field problems in offline status

**Change:** Point to the startup window when the seconds bound is violated.

The stable errorCode is paired with a narrower errorContext. A configuration problem is not evidence of a network outage. The check returns no raw file data.

[Executable case 8](../tests/scenarios/094-config-issues.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 94 -CaseNumber 8
```
