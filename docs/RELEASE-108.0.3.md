# Release v108.0.3

## Fix discovery limits applying to reports but not automatic selection

**Regression:** Report no truncation for an exhausted set exactly equal to the bound.

DiscoveryMaxCandidates bounds the automatic selection loop itself. An explicit proxy remains independent. A requested report can finish the allowed prefix without repeating earlier validations.

[Executable case 3](../tests/scenarios/108-selection-cap.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 108 -CaseNumber 3
```
