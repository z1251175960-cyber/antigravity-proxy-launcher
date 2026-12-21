# Release v92.0.9

## Read settings and their origin in one pass

**Regression:** Read the file only once when returning values and provenance.

Use Read-LauncherConfig -AsSnapshot when it matters whether an option was supplied, even if its value matches the default. The normal return type stays unchanged. A missing optional file is different from an invalid or unreadable one.

[Executable case 9](../tests/scenarios/092-config-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 92 -CaseNumber 9
```
