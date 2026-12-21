# Release v151.0.10

## Verify a complete exported source directory against a release manifest

**Regression:** Require a VERSION inventory row even for a recomputed reference digest.

Use `.\scripts\Test-ReleaseManifest.ps1 -Root <source> -ManifestPath <trusted-report> -RequireMatch -AsJson`. Only file contents, relative names and version count toward a match; checkout folder name and generation time can differ. Store the reference outside the tree or use the reserved release-manifest.json filename.

[Executable case 10](../tests/scenarios/151-verify-source.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 151 -CaseNumber 10
```
