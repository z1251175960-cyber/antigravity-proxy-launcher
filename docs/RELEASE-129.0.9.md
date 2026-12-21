# Release v129.0.9

## Choose the CONNECT target and reuse launcher discovery policy in diagnostics

**Regression:** Preserve independently chosen preflight and request destinations.

Use -UseEndpointAsProbe for an HTTP CONNECT check to the diagnostic endpoint authority, or supply -ProxyProbeTarget separately. Neither sends the request path in CONNECT. SOCKS checks still stop at the greeting.

[Executable case 9](../tests/scenarios/129-diagnostic-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 129 -CaseNumber 9
```
