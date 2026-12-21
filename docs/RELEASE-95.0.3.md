# Release v95.0.3

## Show which Chromium settings would be injected without printing argv

**Regression:** Count empty argv items separately from embedded spaces in raw text.

The offline configuration check and the actual Windows launcher share the same switch analysis. This describes arguments before a launch, not the behavior of an installed application.

[Executable case 3](../tests/scenarios/095-argument-preview.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 95 -CaseNumber 3
```
