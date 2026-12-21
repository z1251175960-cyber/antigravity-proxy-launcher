# Release v129.0.6

## Choose the CONNECT target and reuse launcher discovery policy in diagnostics

**Regression:** Do not allow protocol-only mode to silently override owner path requirements.

Use -UseEndpointAsProbe for an HTTP CONNECT check to the diagnostic endpoint authority, or supply -ProxyProbeTarget separately. Neither sends the request path in CONNECT. SOCKS checks still stop at the greeting.

[Executable case 6](../tests/scenarios/129-diagnostic-selection.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 129 -CaseNumber 6
```
