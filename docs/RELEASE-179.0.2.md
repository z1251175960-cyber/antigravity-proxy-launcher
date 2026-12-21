# Release v179.0.2

## Test documented workflows from a clean portable extraction

**Regression:** Read and validate the copyable JSON example directly from the guide.

The guide packaged as README.md now separates offline preview, network validation, actual launch, inheritance, shortcuts and recovery. These cases build the real portable ZIP and run its entry points without repository-only helpers.

[Executable case 2](../tests/scenarios/179-portable-recipes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 179 -CaseNumber 2
```
