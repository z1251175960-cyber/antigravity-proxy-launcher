# Release v127.0.6

## Offer HEAD diagnostics alongside synthetic POST and verify curl request construction

**Regression:** Omit fragments while preserving query encoding in the private stdin payload.

Use -Method Head to check a custom HTTPS endpoint without sending POST data. The default POST stays compatible. The endpoint is passed via stdin and all response content is discarded.

[Executable case 6](../tests/scenarios/127-diagnostic-request.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 127 -CaseNumber 6
```
