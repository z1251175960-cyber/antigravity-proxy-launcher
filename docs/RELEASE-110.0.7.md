# Release v110.0.7

## Share a scheduling deadline between Auto selection and its optional report

**Regression:** Start a separate discovery budget after validating an explicit endpoint.

Use -DiscoveryBudgetMilliseconds to prevent starting further candidate checks after a time limit. This does not cancel synchronous Windows queries. An explicit endpoint uses its own normal timeout.

[Executable case 7](../tests/scenarios/110-selection-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 110 -CaseNumber 7
```
