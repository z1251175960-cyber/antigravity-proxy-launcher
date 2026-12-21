# Release v120.0.9

## Explain HTTP CONNECT outcomes without exposing gateway messages

**Change:** Surface temporary service unavailability without assuming a retry time.

The additive httpDisposition field classifies the final numeric status. It does not follow redirects, retry automatically or assume the reason for a server policy. Existing protocol codes are unchanged.

[Executable case 9](../tests/scenarios/120-connect-disposition.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 120 -CaseNumber 9
```
