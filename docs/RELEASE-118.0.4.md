# Release v118.0.4

## Make transport failures and the limits of successful probes explicit

**Regression:** Identify a rejected SOCKS selection as a completed greeting exchange.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 4](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 4
```
