# Release v112.0.1

## Fix the compatibility of bounded rejection totals and expose inventory coverage

**Fix:** Restore the bounded report contract and distinguish complete rejection from partial rejection.

The full suite found a compatibility regression at v111.0.10: allCandidatesRejected historically describes attempted candidates. Keep this behavior and expose allDiscoveredCandidatesRejected for the complete inventory. Both fields are false when nothing ran.

[Executable case 1](../tests/scenarios/112-discovery-coverage.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 112 -CaseNumber 1
```
