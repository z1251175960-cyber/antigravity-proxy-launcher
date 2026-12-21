# Release v112.0.8

## Fix the compatibility of bounded rejection totals and expose inventory coverage

**Change:** Summarize listener rejection reasons not covered by protocol status counts.

The full suite found a compatibility regression at v111.0.10: allCandidatesRejected historically describes attempted candidates. Keep this behavior and expose allDiscoveredCandidatesRejected for the complete inventory. Both fields are false when nothing ran.

[Executable case 8](../tests/scenarios/112-discovery-coverage.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 112 -CaseNumber 8
```
