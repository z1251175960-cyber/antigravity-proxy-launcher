# Release v179.0.1

## Test documented workflows from a clean portable extraction

**Regression:** Check the bundled example using the offline status entry point.

The guide packaged as README.md now separates offline preview, network validation, actual launch, inheritance, shortcuts and recovery. These cases build the real portable ZIP and run its entry points without repository-only helpers.

[Executable case 1](../tests/scenarios/179-portable-recipes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 179 -CaseNumber 1
```
