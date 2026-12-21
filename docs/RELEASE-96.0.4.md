# Release v96.0.4

## Identify conflicting and ineffective profile options

**Change:** Report a competing PAC switch without returning its contents.

The offline check emits one ordered warning code per condition. Settings are not rewritten. A warning is separate from syntax validity or a working connection.

[Executable case 4](../tests/scenarios/096-profile-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 96 -CaseNumber 4
```
