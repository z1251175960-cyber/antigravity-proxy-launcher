# Release v180.0.7

## Verify an optional trusted file digest before decoding a release manifest

**Regression:** Include the trailing line ending rather than hashing a reserialized object.

Supply `-ExpectedSha256` from a trusted reference to Test-ReleaseManifest.ps1. The exact input bytes, including BOM and line endings, are checked before JSON parsing. The manifest file hash and its contentSha256 inventory hash are different values.

[Executable case 7](../tests/scenarios/180-manifest-pin.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 180 -CaseNumber 7
```
