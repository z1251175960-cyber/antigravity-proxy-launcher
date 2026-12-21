# Release v163.0.5

## Persist discovery scope, scheduling budget and candidate cap

**Regression:** Honor the smallest and largest allowed configuration values.

DiscoverySource, DiscoveryMaxCandidates and DiscoveryBudgetMilliseconds can now be set in a JSON profile. Explicit arguments, including zero to disable the scheduling budget, win over valid profile values. Discovery settings do not change an explicit proxy endpoint.

[Executable case 5](../tests/scenarios/163-profile-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 163 -CaseNumber 5
```
