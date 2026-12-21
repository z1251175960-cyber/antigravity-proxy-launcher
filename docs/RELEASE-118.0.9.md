# Release v118.0.9

## Make transport failures and the limits of successful probes explicit

**Change:** Preserve only counts for a successful header section containing private metadata.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 9](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 9
```
