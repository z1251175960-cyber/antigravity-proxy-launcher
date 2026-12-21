# Release v163.0.7

## Persist discovery scope, scheduling budget and candidate cap

**Regression:** Allow command-line zero and default values to override profile limits.

DiscoverySource, DiscoveryMaxCandidates and DiscoveryBudgetMilliseconds can now be set in a JSON profile. Explicit arguments, including zero to disable the scheduling budget, win over valid profile values. Discovery settings do not change an explicit proxy endpoint.

[Executable case 7](../tests/scenarios/163-profile-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 163 -CaseNumber 7
```
