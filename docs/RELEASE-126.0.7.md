# Release v126.0.7

## Fix CIM process lookup failures hiding network diagnostics

**Regression:** Recheck the literal language server prefix and deduplicate process IDs.

Diagnostics tolerate missing process permissions, query each parent only once and cap the process list. A skipped or unavailable inventory is not a claim that the application is stopped.

[Executable case 7](../tests/scenarios/126-process-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 126 -CaseNumber 7
```
