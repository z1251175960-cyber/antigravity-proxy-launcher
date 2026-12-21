# Release v125.0.9

## Let users test only a direct or only a proxied endpoint route

**Regression:** Preserve a skipped verdict in default comparison mode without an available proxy.

diagnose.ps1 -Route Proxy never falls back to a direct request if no verified proxy is available. -Route Direct skips proxy discovery. Both routes remain the default. Route results retain fixed order and explicit skip reasons.

[Executable case 9](../tests/scenarios/125-diagnostic-routes.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 125 -CaseNumber 9
```
