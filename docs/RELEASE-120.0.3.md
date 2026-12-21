# Release v120.0.3

## Explain HTTP CONNECT outcomes without exposing gateway messages

**Change:** Recognize redirect responses without making a second request.

The additive httpDisposition field classifies the final numeric status. It does not follow redirects, retry automatically or assume the reason for a server policy. Existing protocol codes are unchanged.

[Executable case 3](../tests/scenarios/120-connect-disposition.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 120 -CaseNumber 3
```
