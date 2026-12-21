# Release v92.0.4

## Read settings and their origin in one pass

**Regression:** Recognize an explicitly specified false that matches the default.

Use Read-LauncherConfig -AsSnapshot when it matters whether an option was supplied, even if its value matches the default. The normal return type stays unchanged. A missing optional file is different from an invalid or unreadable one.

[Executable case 4](../tests/scenarios/092-config-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 92 -CaseNumber 4
```
