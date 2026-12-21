# Release v143.0.10

## Validate the portable ZIP directory without extraction

**Regression:** Read the real package directory without extracting or executing any member.

The offline verifier accepts exactly the known file names and regular members. It rejects duplicate names, case aliases, unexpected content and over-limit declared sizes before reading entry streams.

[Executable case 10](../tests/scenarios/143-zip-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 143 -CaseNumber 10
```
