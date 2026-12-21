# Release v127.0.2

## Offer HEAD diagnostics alongside synthetic POST and verify curl request construction

**Regression:** Keep the synthetic POST payload stable and free of user data.

Use -Method Head to check a custom HTTPS endpoint without sending POST data. The default POST stays compatible. The endpoint is passed via stdin and all response content is discarded.

[Executable case 2](../tests/scenarios/127-diagnostic-request.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 127 -CaseNumber 2
```
