# Release v163.0.10

## Persist discovery scope, scheduling budget and candidate cap

**Regression:** Compare discovery policy in canonical order even when input properties are reversed.

DiscoverySource, DiscoveryMaxCandidates and DiscoveryBudgetMilliseconds can now be set in a JSON profile. Explicit arguments, including zero to disable the scheduling budget, win over valid profile values. Discovery settings do not change an explicit proxy endpoint.

[Executable case 10](../tests/scenarios/163-profile-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 163 -CaseNumber 10
```
