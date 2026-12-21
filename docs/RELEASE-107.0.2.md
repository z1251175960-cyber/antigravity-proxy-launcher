# Release v107.0.2

## Let users select a single source for automatic discovery

**Regression:** Use registry discovery without inspecting application runtime files.

The launcher and status commands can select one provider without reading unrelated proxy candidate sources. Active owner caching is limited to one inventory, never reused for validation.

[Executable case 2](../tests/scenarios/107-source-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 107 -CaseNumber 2
```
