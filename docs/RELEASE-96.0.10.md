# Release v96.0.10

## Identify conflicting and ineffective profile options

**Regression:** Treat lookalikes and text after the option terminator as data.

The offline check emits one ordered warning code per condition. Settings are not rewritten. A warning is separate from syntax validity or a working connection.

[Executable case 10](../tests/scenarios/096-profile-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 96 -CaseNumber 10
```
