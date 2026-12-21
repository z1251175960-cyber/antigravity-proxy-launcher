# Release v126.0.1

## Fix CIM process lookup failures hiding network diagnostics

**Fix:** Preserve a usable unavailable result when CIM is disabled.

Diagnostics tolerate missing process permissions, query each parent only once and cap the process list. A skipped or unavailable inventory is not a claim that the application is stopped.

[Executable case 1](../tests/scenarios/126-process-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 126 -CaseNumber 1
```
