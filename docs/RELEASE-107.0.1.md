# Release v107.0.1

## Let users select a single source for automatic discovery

**Change:** Read only inherited proxy endpoints when the environment is selected.

The launcher and status commands can select one provider without reading unrelated proxy candidate sources. Active owner caching is limited to one inventory, never reused for validation.

[Executable case 1](../tests/scenarios/107-source-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 107 -CaseNumber 1
```
