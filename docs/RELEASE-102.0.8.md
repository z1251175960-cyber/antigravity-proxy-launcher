# Release v102.0.8

## Fix candidate metadata leaking across independent discovery calls

**Regression:** Do not reorder interleaved candidate evidence by port or source name.

Each merged endpoint gets its own source array. Identity remains scheme, canonical hostname and explicit port. Source order and candidate priority are stable.

[Executable case 8](../tests/scenarios/102-candidate-merge.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 102 -CaseNumber 8
```
