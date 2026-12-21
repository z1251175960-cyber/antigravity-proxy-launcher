# Release v143.0.7

## Validate the portable ZIP directory without extraction

**Regression:** Reject non-regular Unix file types and Windows directory or reparse attributes.

The offline verifier accepts exactly the known file names and regular members. It rejects duplicate names, case aliases, unexpected content and over-limit declared sizes before reading entry streams.

[Executable case 7](../tests/scenarios/143-zip-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 143 -CaseNumber 7
```
