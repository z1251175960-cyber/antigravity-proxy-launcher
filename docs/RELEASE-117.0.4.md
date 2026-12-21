# Release v117.0.4

## Explain SOCKS5 greeting results without attempting authentication

**Regression:** Keep the existing authentication-required code without attempting login.

The existing codes remain compatible. SocksMethodResult identifies a complete, unsupported or truncated greeting. A successful greeting is not evidence of a successful destination connection. [RFC 1928 section 3](https://www.rfc-editor.org/rfc/rfc1928.html#section-3).

[Executable case 4](../tests/scenarios/117-socks-method.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 117 -CaseNumber 4
```
