# Release v176.0.4

## Audit release notes against executable scenarios without running test code

**Regression:** Check that the series catalog actually links the script.

Run `.\scripts\Test-ScenarioIndex.ps1 -AsJson` to check the series catalog, changelog headings, titles and case commands against parsed PowerShell declarations. This source inventory is separate from passing the runtime tests or verifying Git tags.

[Executable case 4](../tests/scenarios/176-scenario-index.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 176 -CaseNumber 4
```
