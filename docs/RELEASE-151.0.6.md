# Release v151.0.6

## Verify a complete exported source directory against a release manifest

**Regression:** Detect a version metadata mismatch even with a matching inventory digest.

Use `.\scripts\Test-ReleaseManifest.ps1 -Root <source> -ManifestPath <trusted-report> -RequireMatch -AsJson`. Only file contents, relative names and version count toward a match; checkout folder name and generation time can differ. Store the reference outside the tree or use the reserved release-manifest.json filename.

[Executable case 6](../tests/scenarios/151-verify-source.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 151 -CaseNumber 6
```
