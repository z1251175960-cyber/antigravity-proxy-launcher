# Release v106.0.9

## Fix process lookup failures obscuring later candidates

**Regression:** Verify matching absolute executable paths with spaces and Windows casing.

Process identity is evidence for local selection, not a publisher or signature check. Unavailable paths remain distinct from observed mismatches. Lookup failures never supply an affirmative owner.

[Executable case 9](../tests/scenarios/106-owner-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 106 -CaseNumber 9
```
