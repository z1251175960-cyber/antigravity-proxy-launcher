# Release v119.0.8

## Carry transport scope and timing through status, reports and validation output

**Change:** Include per-attempt measurement data without a second handshake.

The proxyProbe object contains phase, scope and timing without headers, process paths or free-text details. A null observation means the protocol probe did not run.

[Executable case 8](../tests/scenarios/119-probe-reporting.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 119 -CaseNumber 8
```
