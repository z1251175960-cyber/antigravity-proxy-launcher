# Release v166.0.2

## Explain the effective launch settings after command-line overrides

**Regression:** Remove an obsolete PAC warning when the user clears raw profile arguments.

PlanOnly now reports the same warning vocabulary as ConfigOnly, but applies it after merging arguments. Ignored file options do not create stale warnings. The command reports only controlled codes and advice, not argument text or proxy values.

[Executable case 2](../tests/scenarios/166-plan-warnings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 166 -CaseNumber 2
```
