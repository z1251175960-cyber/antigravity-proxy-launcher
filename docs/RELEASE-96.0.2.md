# Release v96.0.2

## Identify conflicting and ineffective profile options

**Change:** Flag competing bypass assignments in raw arguments.

The offline check emits one ordered warning code per condition. Settings are not rewritten. A warning is separate from syntax validity or a working connection.

[Executable case 2](../tests/scenarios/096-profile-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 96 -CaseNumber 2
```
