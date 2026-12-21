# Release v94.0.1

## Classify file, parsing and field problems in offline status

**Change:** Identify a directory supplied instead of a JSON profile.

The stable errorCode is paired with a narrower errorContext. A configuration problem is not evidence of a network outage. The check returns no raw file data.

[Executable case 1](../tests/scenarios/094-config-issues.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 94 -CaseNumber 1
```
