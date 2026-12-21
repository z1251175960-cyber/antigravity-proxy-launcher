# Release v110.0.5

## Share a scheduling deadline between Auto selection and its optional report

**Regression:** Prefer the candidate limit if no further attempt was permitted anyway.

Use -DiscoveryBudgetMilliseconds to prevent starting further candidate checks after a time limit. This does not cancel synchronous Windows queries. An explicit endpoint uses its own normal timeout.

[Executable case 5](../tests/scenarios/110-selection-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 110 -CaseNumber 5
```
