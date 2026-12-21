# Release v180.0.3

## Verify an optional trusted file digest before decoding a release manifest

**Regression:** Accept the lowercase hexadecimal spelling used in a checksum listing.

Supply `-ExpectedSha256` from a trusted reference to Test-ReleaseManifest.ps1. The exact input bytes, including BOM and line endings, are checked before JSON parsing. The manifest file hash and its contentSha256 inventory hash are different values.

[Executable case 3](../tests/scenarios/180-manifest-pin.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 180 -CaseNumber 3
```
