# Release v166.0.4

## Explain the effective launch settings after command-line overrides

**Regression:** Suppress a profile wildcard warning when the CLI provides a narrow replacement.

PlanOnly now reports the same warning vocabulary as ConfigOnly, but applies it after merging arguments. Ignored file options do not create stale warnings. The command reports only controlled codes and advice, not argument text or proxy values.

[Executable case 4](../tests/scenarios/166-plan-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 166 -CaseNumber 4
```
