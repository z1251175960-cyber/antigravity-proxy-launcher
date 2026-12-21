# Release v108.0.7

## Fix discovery limits applying to reports but not automatic selection

**Regression:** Do not enumerate the rest of an allowed prefix after a success without a report.

DiscoveryMaxCandidates bounds the automatic selection loop itself. An explicit proxy remains independent. A requested report can finish the allowed prefix without repeating earlier validations.

[Executable case 7](../tests/scenarios/108-selection-cap.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 108 -CaseNumber 7
```
