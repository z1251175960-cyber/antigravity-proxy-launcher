# Release v128.0.9

## Retain other route results when the diagnostic client fails

**Regression:** Pass request timeout and method unchanged through the measurement layer.

Each route reports elapsed milliseconds, excluding proxy selection. Intentional skips have no duration. An unavailable client is not proof that the network failed.

[Executable case 9](../tests/scenarios/128-diagnostic-timing.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 128 -CaseNumber 9
```
