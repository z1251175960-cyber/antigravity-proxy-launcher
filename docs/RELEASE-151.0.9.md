# Release v151.0.9

## Verify a complete exported source directory against a release manifest

**Regression:** Reject malformed and unsupported reports with a bounded generic error.

Use `.\scripts\Test-ReleaseManifest.ps1 -Root <source> -ManifestPath <trusted-report> -RequireMatch -AsJson`. Only file contents, relative names and version count toward a match; checkout folder name and generation time can differ. Store the reference outside the tree or use the reserved release-manifest.json filename.

[Executable case 9](../tests/scenarios/151-verify-source.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 151 -CaseNumber 9
```
