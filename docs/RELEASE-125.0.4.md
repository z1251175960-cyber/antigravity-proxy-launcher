# Release v125.0.4

## Let users test only a direct or only a proxied endpoint route

**Regression:** Keep plain-text output explicit when neither endpoint request could run.

diagnose.ps1 -Route Proxy never falls back to a direct request if no verified proxy is available. -Route Direct skips proxy discovery. Both routes remain the default. Route results retain fixed order and explicit skip reasons.

[Executable case 4](../tests/scenarios/125-diagnostic-routes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 125 -CaseNumber 4
```
