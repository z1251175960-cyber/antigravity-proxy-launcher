# Release v109.0.6

## Limit the time spent scheduling discovery report probes

**Regression:** Record the actual per-attempt allowance in the report.

DiscoveryBudgetMilliseconds is an opt-in scheduling budget. OS enumeration work is not preempted. New probes get at most the remaining budget; attempts never made are not counted as failures.

[Executable case 6](../tests/scenarios/109-report-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 109 -CaseNumber 6
```
