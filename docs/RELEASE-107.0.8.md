# Release v107.0.8

## Let users select a single source for automatic discovery

**Regression:** Do not invent multiple Windows source labels for one case-insensitive variable.

The launcher and status commands can select one provider without reading unrelated proxy candidate sources. Active owner caching is limited to one inventory, never reused for validation.

[Executable case 8](../tests/scenarios/107-source-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 107 -CaseNumber 8
```
