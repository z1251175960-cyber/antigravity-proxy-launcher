# Release v107.0.3

## Let users select a single source for automatic discovery

**Regression:** Select only supported Clash settings and skip listener enumeration.

The launcher and status commands can select one provider without reading unrelated proxy candidate sources. Active owner caching is limited to one inventory, never reused for validation.

[Executable case 3](../tests/scenarios/107-source-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 107 -CaseNumber 3
```
