# Release v107.0.7

## Let users select a single source for automatic discovery

**Regression:** Cache one process observation for multiple ports only within an active scan.

The launcher and status commands can select one provider without reading unrelated proxy candidate sources. Active owner caching is limited to one inventory, never reused for validation.

[Executable case 7](../tests/scenarios/107-source-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 107 -CaseNumber 7
```
