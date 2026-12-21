# Release v141.0.9

## Create a minimal status report for support requests

**Regression:** Keep a rejected HTTP status and authentication category in a support report.

Get-AntigravityProxyStatus.ps1 -Shareable projects an explicit JSON field list. It omits app paths, proxy and destination addresses, process details, bypass strings, raw errors and individual discovery attempts.

[Executable case 9](../tests/scenarios/141-shareable-status.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 141 -CaseNumber 9
```
