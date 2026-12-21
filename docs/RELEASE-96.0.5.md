# Release v96.0.5

## Identify conflicting and ineffective profile options

**Change:** Detect an explicit proxy auto detection option ahead of the delimiter.

The offline check emits one ordered warning code per condition. Settings are not rewritten. A warning is separate from syntax validity or a working connection.

[Executable case 5](../tests/scenarios/096-profile-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 96 -CaseNumber 5
```
