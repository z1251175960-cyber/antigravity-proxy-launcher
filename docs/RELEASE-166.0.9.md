# Release v166.0.9

## Explain the effective launch settings after command-line overrides

**Regression:** Keep empty hints in JSON when configuration loading is disabled.

PlanOnly now reports the same warning vocabulary as ConfigOnly, but applies it after merging arguments. Ignored file options do not create stale warnings. The command reports only controlled codes and advice, not argument text or proxy values.

[Executable case 9](../tests/scenarios/166-plan-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 166 -CaseNumber 9
```
