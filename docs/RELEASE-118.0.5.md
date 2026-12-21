# Release v118.0.5

## Make transport failures and the limits of successful probes explicit

**Regression:** Keep status-based refusals at the HTTP phase with no raw response fields.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 5](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 5
```
