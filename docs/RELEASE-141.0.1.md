# Release v141.0.1

## Create a minimal status report for support requests

**Change:** Provide a minimal status document with independent app and proxy error codes.

Get-AntigravityProxyStatus.ps1 -Shareable projects an explicit JSON field list. It omits app paths, proxy and destination addresses, process details, bypass strings, raw errors and individual discovery attempts.

[Executable case 1](../tests/scenarios/141-shareable-status.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 141 -CaseNumber 1
```
