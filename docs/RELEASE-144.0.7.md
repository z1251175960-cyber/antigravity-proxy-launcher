# Release v144.0.7

## Check bounded decompression against the source payload

**Regression:** Read one full-size member without PowerShell byte enumeration.

The verifier reads only allowlisted entries. It checks the actual number of bytes and SHA-256 of each member, including VERSION and the mapped Windows guide, without extracting files.

[Executable case 7](../tests/scenarios/144-zip-content.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 144 -CaseNumber 7
```
