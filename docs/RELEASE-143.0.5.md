# Release v143.0.5

## Validate the portable ZIP directory without extraction

**Regression:** Require the original case and canonical entry separator.

The offline verifier accepts exactly the known file names and regular members. It rejects duplicate names, case aliases, unexpected content and over-limit declared sizes before reading entry streams.

[Executable case 5](../tests/scenarios/143-zip-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 143 -CaseNumber 5
```
