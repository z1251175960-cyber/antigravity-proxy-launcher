# Release v108.0.8

## Fix discovery limits applying to reports but not automatic selection

**Regression:** Exclude explicit endpoint validation from automatic selection counters.

DiscoveryMaxCandidates bounds the automatic selection loop itself. An explicit proxy remains independent. A requested report can finish the allowed prefix without repeating earlier validations.

[Executable case 8](../tests/scenarios/108-selection-cap.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 108 -CaseNumber 8
```
