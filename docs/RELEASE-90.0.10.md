# Release v90.0.10

## Apply hostname validation to CONNECT probe destinations

**Regression:** Render compressed IPv6 targets with their brackets and explicit port.

The probe target is validated and normalized locally before a request is built. This does not contact the target or test whether it is available.

[Executable case 10](../tests/scenarios/090-connect-targets.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 90 -CaseNumber 10
```
