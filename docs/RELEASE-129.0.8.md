# Release v129.0.8

## Choose the CONNECT target and reuse launcher discovery policy in diagnostics

**Regression:** Verify the endpoint opt-in on the actual first and second CONNECT messages.

Use -UseEndpointAsProbe for an HTTP CONNECT check to the diagnostic endpoint authority, or supply -ProxyProbeTarget separately. Neither sends the request path in CONNECT. SOCKS checks still stop at the greeting.

[Executable case 8](../tests/scenarios/129-diagnostic-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 129 -CaseNumber 8
```
