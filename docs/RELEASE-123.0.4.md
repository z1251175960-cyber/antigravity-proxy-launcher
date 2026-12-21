# Release v123.0.4

## Explain curl failures without publishing stderr or response bodies

**Change:** Separate a connection failure from an empty HTTP reply.

The per-route code distinguishes client, DNS, connection, TLS and transfer failures. Only a completed HTTP exchange is reachable. Refer to [curl error codes](https://curl.se/libcurl/c/libcurl-errors.html).

[Executable case 4](../tests/scenarios/123-curl-results.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 123 -CaseNumber 4
```
