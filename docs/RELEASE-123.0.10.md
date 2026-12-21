# Release v123.0.10

## Explain curl failures without publishing stderr or response bodies

**Regression:** Keep an unknown curl exit code numeric while retaining a stable category.

The per-route code distinguishes client, DNS, connection, TLS and transfer failures. Only a completed HTTP exchange is reachable. Refer to [curl error codes](https://curl.se/libcurl/c/libcurl-errors.html).

[Executable case 10](../tests/scenarios/123-curl-results.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 123 -CaseNumber 10
```
