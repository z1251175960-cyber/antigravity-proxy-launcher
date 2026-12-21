# Release v106.0.3

## Fix process lookup failures obscuring later candidates

**Regression:** Distinguish a process that disappeared from an ambiguous result set.

Process identity is evidence for local selection, not a publisher or signature check. Unavailable paths remain distinct from observed mismatches. Lookup failures never supply an affirmative owner.

[Executable case 3](../tests/scenarios/106-owner-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 106 -CaseNumber 3
```
