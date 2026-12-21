# Release v102.0.6

## Fix candidate metadata leaking across independent discovery calls

**Regression:** Canonicalize compressed and expanded IPv6 references into one entry.

Each merged endpoint gets its own source array. Identity remains scheme, canonical hostname and explicit port. Source order and candidate priority are stable.

[Executable case 6](../tests/scenarios/102-candidate-merge.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 102 -CaseNumber 6
```
