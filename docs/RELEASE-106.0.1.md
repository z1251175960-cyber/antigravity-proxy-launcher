# Release v106.0.1

## Fix process lookup failures obscuring later candidates

**Fix:** Convert a failed process query to negative evidence rather than aborting discovery.

Process identity is evidence for local selection, not a publisher or signature check. Unavailable paths remain distinct from observed mismatches. Lookup failures never supply an affirmative owner.

[Executable case 1](../tests/scenarios/106-owner-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 106 -CaseNumber 1
```
