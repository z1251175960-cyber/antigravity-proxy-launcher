# Release v181.0.10

## Connect release-gate evidence to the files shipped in the portable ZIP

**Regression:** Verify the final portable ZIP against a fully regenerated and pinned source manifest.

The gate, build command and package verifier expose portableContentSha256. It covers the 12 extracted names, sizes and hashes in ordinal order, with the Windows guide mapped to README.md. Compare it only for matching source bytes. Use the archive SHA-256 to verify the exact ZIP.

[Executable case 10](../tests/scenarios/181-delivery-integrity.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 181 -CaseNumber 10
```
