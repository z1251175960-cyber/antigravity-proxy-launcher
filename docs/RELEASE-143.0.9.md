# Release v143.0.9

## Validate the portable ZIP directory without extraction

**Regression:** Bound the sum even when each declared entry fits its own limit.

The offline verifier accepts exactly the known file names and regular members. It rejects duplicate names, case aliases, unexpected content and over-limit declared sizes before reading entry streams.

[Executable case 9](../tests/scenarios/143-zip-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 143 -CaseNumber 9
```
