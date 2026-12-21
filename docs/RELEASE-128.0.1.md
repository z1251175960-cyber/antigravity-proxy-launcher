# Release v128.0.1

## Retain other route results when the diagnostic client fails

**Change:** Isolate an unavailable HTTP client from endpoint reachability verdicts.

Each route reports elapsed milliseconds, excluding proxy selection. Intentional skips have no duration. An unavailable client is not proof that the network failed.

[Executable case 1](../tests/scenarios/128-diagnostic-timing.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 128 -CaseNumber 1
```
