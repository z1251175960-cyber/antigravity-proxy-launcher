# Release v95.0.9

## Show which Chromium settings would be injected without printing argv

**Regression:** Preserve mixed-case raw options and show the matching injection decision.

The offline configuration check and the actual Windows launcher share the same switch analysis. This describes arguments before a launch, not the behavior of an installed application.

[Executable case 9](../tests/scenarios/095-argument-preview.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 95 -CaseNumber 9
```
