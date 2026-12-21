# Release v90.0.5

## Apply hostname validation to CONNECT probe destinations

**Regression:** Check target lengths before building a request.

The probe target is validated and normalized locally before a request is built. This does not contact the target or test whether it is available.

[Executable case 5](../tests/scenarios/090-connect-targets.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 90 -CaseNumber 5
```
