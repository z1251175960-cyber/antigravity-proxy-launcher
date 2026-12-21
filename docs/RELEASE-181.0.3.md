# Release v181.0.3

## Connect release-gate evidence to the files shipped in the portable ZIP

**Regression:** Normalize the order of ZIP member metadata without reordering the input.

The gate, build command and package verifier expose portableContentSha256. It covers the 12 extracted names, sizes and hashes in ordinal order, with the Windows guide mapped to README.md. Compare it only for matching source bytes. Use the archive SHA-256 to verify the exact ZIP.

[Executable case 3](../tests/scenarios/181-delivery-integrity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 181 -CaseNumber 3
```
