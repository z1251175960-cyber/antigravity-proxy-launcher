# Release v179.0.6

## Test documented workflows from a clean portable extraction

**Regression:** Exercise an isolated bypass policy in a portable support report.

The guide packaged as README.md now separates offline preview, network validation, actual launch, inheritance, shortcuts and recovery. These cases build the real portable ZIP and run its entry points without repository-only helpers.

[Executable case 6](../tests/scenarios/179-portable-recipes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 179 -CaseNumber 6
```
