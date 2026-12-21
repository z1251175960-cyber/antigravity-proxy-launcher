# Release v109.0.4

## Limit the time spent scheduling discovery report probes

**Regression:** Stop before the first listener lookup after budget exhaustion.

DiscoveryBudgetMilliseconds is an opt-in scheduling budget. OS enumeration work is not preempted. New probes get at most the remaining budget; attempts never made are not counted as failures.

[Executable case 4](../tests/scenarios/109-report-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 109 -CaseNumber 4
```
