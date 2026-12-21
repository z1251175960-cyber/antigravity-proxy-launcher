# Release v128.0.8

## Retain other route results when the diagnostic client fails

**Regression:** Do not hide a successful proxy route if the direct client was unavailable.

Each route reports elapsed milliseconds, excluding proxy selection. Intentional skips have no duration. An unavailable client is not proof that the network failed.

[Executable case 8](../tests/scenarios/128-diagnostic-timing.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 128 -CaseNumber 8
```
