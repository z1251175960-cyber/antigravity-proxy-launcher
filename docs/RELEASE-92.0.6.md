# Release v92.0.6

## Read settings and their origin in one pass

**Regression:** Do not lose an intentionally empty argument array in a snapshot.

Use Read-LauncherConfig -AsSnapshot when it matters whether an option was supplied, even if its value matches the default. The normal return type stays unchanged. A missing optional file is different from an invalid or unreadable one.

[Executable case 6](../tests/scenarios/092-config-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 92 -CaseNumber 6
```
