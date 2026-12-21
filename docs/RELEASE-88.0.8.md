# Release v88.0.8

## Restrict numeric host parsing to dotted decimal

**Regression:** Leave ordinary hostnames that start with numbers to the DNS checker.

Proxy configuration accepts IPv4 addresses written as four decimal octets. This makes endpoint spelling independent of the platform URI reader. This check parses text offline.

[Executable case 8](../tests/scenarios/088-numeric-endpoints.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 88 -CaseNumber 8
```
