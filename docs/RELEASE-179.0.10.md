# Release v179.0.10

## Test documented workflows from a clean portable extraction

**Regression:** Resolve every PowerShell script path in the portable guide against its ZIP contents.

The guide packaged as README.md now separates offline preview, network validation, actual launch, inheritance, shortcuts and recovery. These cases build the real portable ZIP and run its entry points without repository-only helpers.

[Executable case 10](../tests/scenarios/179-portable-recipes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 179 -CaseNumber 10
```
