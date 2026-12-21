# Release v163.0.9

## Persist discovery scope, scheduling budget and candidate cap

**Regression:** Reject a malformed policy before contacting even an explicit loopback proxy.

DiscoverySource, DiscoveryMaxCandidates and DiscoveryBudgetMilliseconds can now be set in a JSON profile. Explicit arguments, including zero to disable the scheduling budget, win over valid profile values. Discovery settings do not change an explicit proxy endpoint.

[Executable case 9](../tests/scenarios/163-profile-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 163 -CaseNumber 9
```
