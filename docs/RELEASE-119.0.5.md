# Release v119.0.5

## Carry transport scope and timing through status, reports and validation output

**Regression:** Propagate a received informational count and final header size into JSON status.

The proxyProbe object contains phase, scope and timing without headers, process paths or free-text details. A null observation means the protocol probe did not run.

[Executable case 5](../tests/scenarios/119-probe-reporting.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 119 -CaseNumber 5
```
