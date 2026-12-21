# Release v88.0.2

## Restrict numeric host parsing to dotted decimal

**Regression:** Reject three-component network shorthand.

Proxy configuration accepts IPv4 addresses written as four decimal octets. This makes endpoint spelling independent of the platform URI reader. This check parses text offline.

[Executable case 2](../tests/scenarios/088-numeric-endpoints.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 88 -CaseNumber 2
```
