# Release v175.0.6

## Check offline JSON shapes and values across PowerShell engines

**Regression:** Require concrete evidence that the right example file was compared.

The cross-host contract now covers ConfigOnly, explicit example comparisons and PlanOnly as well as status and launcher errors. It checks exit status, shape, boolean types, empty arrays, single-item arrays, nulls and warning order. Matching the same invalid data on both hosts is not success.

[Executable case 6](../tests/scenarios/175-offline-contract.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 175 -CaseNumber 6
```
