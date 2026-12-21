# Release v118.0.6

## Make transport failures and the limits of successful probes explicit

**Regression:** Mark a missing reply as an attempted exchange without claiming a status code.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 6](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 6
```
