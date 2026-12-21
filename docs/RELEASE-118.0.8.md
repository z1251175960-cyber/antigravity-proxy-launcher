# Release v118.0.8

## Make transport failures and the limits of successful probes explicit

**Regression:** Use one monotonic elapsed time when response delivery exceeds the probe timeout.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 8](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 8
```
