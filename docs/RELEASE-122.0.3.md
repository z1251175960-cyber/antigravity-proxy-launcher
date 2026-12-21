# Release v122.0.3

## Fix ambiguous diagnostic endpoint authorities before URI normalization

**Regression:** Reject an IPv6 zone suffix that would be lost in the diagnostic authority.

Use HTTPS, an ASCII DNS name or a literal IP, and an optional numeric port. Paths may use percent encoding. The diagnostic endpoint is not the same as the proxy server or the CONNECT probe target.

[Executable case 3](../tests/scenarios/122-diagnostic-endpoint.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 122 -CaseNumber 3
```
