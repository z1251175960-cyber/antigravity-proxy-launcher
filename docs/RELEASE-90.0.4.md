# Release v90.0.4

## Apply hostname validation to CONNECT probe destinations

**Regression:** Require ordinary DNS label edges for the target.

The probe target is validated and normalized locally before a request is built. This does not contact the target or test whether it is available.

[Executable case 4](../tests/scenarios/090-connect-targets.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 90 -CaseNumber 4
```
