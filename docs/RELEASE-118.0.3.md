# Release v118.0.3

## Make transport failures and the limits of successful probes explicit

**Regression:** Mark a failed HTTPS proxy negotiation as TLS, not a destination refusal.

ProbePhase identifies where the probe ended. ProbeScope describes what was attempted, not what succeeded. Elapsed milliseconds include TCP setup and all subsequent operations within the shared deadline.

[Executable case 3](../tests/scenarios/118-probe-phases.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 118 -CaseNumber 3
```
