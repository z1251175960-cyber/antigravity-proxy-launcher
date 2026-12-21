# Release v106.0.2

## Fix process lookup failures obscuring later candidates

**Regression:** Ignore invalid system IDs before issuing process queries.

Process identity is evidence for local selection, not a publisher or signature check. Unavailable paths remain distinct from observed mismatches. Lookup failures never supply an affirmative owner.

[Executable case 2](../tests/scenarios/106-owner-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 106 -CaseNumber 2
```
