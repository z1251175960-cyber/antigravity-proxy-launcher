# Release v122.0.5

## Fix ambiguous diagnostic endpoint authorities before URI normalization

**Regression:** Reject empty and non-empty user information in the raw authority.

Use HTTPS, an ASCII DNS name or a literal IP, and an optional numeric port. Paths may use percent encoding. The diagnostic endpoint is not the same as the proxy server or the CONNECT probe target.

[Executable case 5](../tests/scenarios/122-diagnostic-endpoint.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 122 -CaseNumber 5
```
