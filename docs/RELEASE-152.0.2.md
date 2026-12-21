# Release v152.0.2

## Fix metadata for hidden and vanishing configuration files

**Regression:** Keep the distinction between absent optional settings and a loaded empty profile.

Local metadata now distinguishes missing paths from non-file inputs, reads hidden files literally and loads an observed file as required. It reports field names, timeout settings and argument/bypass counts without returning raw arguments, application paths or bypass rules.

[Executable case 2](../tests/scenarios/152-profile-metadata.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 152 -CaseNumber 2
```
