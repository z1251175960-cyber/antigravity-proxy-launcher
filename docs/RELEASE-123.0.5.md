# Release v123.0.5

## Explain curl failures without publishing stderr or response bodies

**Change:** Use transport completion rather than a partial HTTP response as success.

The per-route code distinguishes client, DNS, connection, TLS and transfer failures. Only a completed HTTP exchange is reachable. Refer to [curl error codes](https://curl.se/libcurl/c/libcurl-errors.html).

[Executable case 5](../tests/scenarios/123-curl-results.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 123 -CaseNumber 5
```
