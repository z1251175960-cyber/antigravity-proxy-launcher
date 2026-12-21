# Release v108.0.10

## Fix discovery limits applying to reports but not automatic selection

**Change:** Give launcher and status the same validated discovery cap and report selection counts.

DiscoveryMaxCandidates bounds the automatic selection loop itself. An explicit proxy remains independent. A requested report can finish the allowed prefix without repeating earlier validations.

[Executable case 10](../tests/scenarios/108-selection-cap.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 108 -CaseNumber 10
```
