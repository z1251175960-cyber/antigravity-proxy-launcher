# Release v181.0.8

## Connect release-gate evidence to the files shipped in the portable ZIP

**Regression:** Allow either case for SHA hex but reject truncated or invalid input digests.

The gate, build command and package verifier expose portableContentSha256. It covers the 12 extracted names, sizes and hashes in ordinal order, with the Windows guide mapped to README.md. Compare it only for matching source bytes. Use the archive SHA-256 to verify the exact ZIP.

[Executable case 8](../tests/scenarios/181-delivery-integrity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 181 -CaseNumber 8
```
