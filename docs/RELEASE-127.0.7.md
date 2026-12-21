# Release v127.0.7

## Offer HEAD diagnostics alongside synthetic POST and verify curl request construction

**Regression:** Recheck callers that supply a Uri object directly to the request builder.

Use -Method Head to check a custom HTTPS endpoint without sending POST data. The default POST stays compatible. The endpoint is passed via stdin and all response content is discarded.

[Executable case 7](../tests/scenarios/127-diagnostic-request.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 127 -CaseNumber 7
```
