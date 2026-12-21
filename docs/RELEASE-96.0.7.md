# Release v96.0.7

## Identify conflicting and ineffective profile options

**Change:** Call out inactive file bypass rules when Chromium injection is disabled.

The offline check emits one ordered warning code per condition. Settings are not rewritten. A warning is separate from syntax validity or a working connection.

[Executable case 7](../tests/scenarios/096-profile-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 96 -CaseNumber 7
```
