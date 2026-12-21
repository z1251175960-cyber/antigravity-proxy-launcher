# Release v176.0.7

## Audit release notes against executable scenarios without running test code

**Regression:** Reject a duplicated changelog heading without relying on substring counts.

Run `.\scripts\Test-ScenarioIndex.ps1 -AsJson` to check the series catalog, changelog headings, titles and case commands against parsed PowerShell declarations. This source inventory is separate from passing the runtime tests or verifying Git tags.

[Executable case 7](../tests/scenarios/176-scenario-index.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 176 -CaseNumber 7
```
