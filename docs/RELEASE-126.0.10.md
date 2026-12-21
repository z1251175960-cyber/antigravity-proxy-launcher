# Release v126.0.10

## Fix CIM process lookup failures hiding network diagnostics

**Change:** Expose an opt-out switch and process collection state in diagnostic JSON.

Diagnostics tolerate missing process permissions, query each parent only once and cap the process list. A skipped or unavailable inventory is not a claim that the application is stopped.

[Executable case 10](../tests/scenarios/126-process-snapshot.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 126 -CaseNumber 10
```
