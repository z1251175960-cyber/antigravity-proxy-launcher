# Release v122.0.9

## Fix ambiguous diagnostic endpoint authorities before URI normalization

**Change:** Preserve ports and brackets on valid IPv6 diagnostic endpoints.

Use HTTPS, an ASCII DNS name or a literal IP, and an optional numeric port. Paths may use percent encoding. The diagnostic endpoint is not the same as the proxy server or the CONNECT probe target.

[Executable case 9](../tests/scenarios/122-diagnostic-endpoint.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 122 -CaseNumber 9
```
