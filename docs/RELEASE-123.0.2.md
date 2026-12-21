# Release v123.0.2

## Explain curl failures without publishing stderr or response bodies

**Change:** Explain unsupported protocol, curl initialization and URL format errors.

The per-route code distinguishes client, DNS, connection, TLS and transfer failures. Only a completed HTTP exchange is reachable. Refer to [curl error codes](https://curl.se/libcurl/c/libcurl-errors.html).

[Executable case 2](../tests/scenarios/123-curl-results.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 123 -CaseNumber 2
```
