# Release v152.0.1

## Fix metadata for hidden and vanishing configuration files

**Fix:** Read hidden configuration metadata by literal path and preserve byte size.

Local metadata now distinguishes missing paths from non-file inputs, reads hidden files literally and loads an observed file as required. It reports field names, timeout settings and argument/bypass counts without returning raw arguments, application paths or bypass rules.

[Executable case 1](../tests/scenarios/152-profile-metadata.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 152 -CaseNumber 1
```
