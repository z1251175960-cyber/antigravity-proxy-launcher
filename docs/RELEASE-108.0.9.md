# Release v108.0.9

## Fix discovery limits applying to reports but not automatic selection

**Change:** Expose an actionable reason for a truncated unsuccessful search.

DiscoveryMaxCandidates bounds the automatic selection loop itself. An explicit proxy remains independent. A requested report can finish the allowed prefix without repeating earlier validations.

[Executable case 9](../tests/scenarios/108-selection-cap.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 108 -CaseNumber 9
```
