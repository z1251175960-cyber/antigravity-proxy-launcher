# Release v144.0.10

## Check bounded decompression against the source payload

**Regression:** Detect a same-length substitution rather than trusting a length check.

The verifier reads only allowlisted entries. It checks the actual number of bytes and SHA-256 of each member, including VERSION and the mapped Windows guide, without extracting files.

[Executable case 10](../tests/scenarios/144-zip-content.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 144 -CaseNumber 10
```
