# Release v120.0.7

## Explain HTTP CONNECT outcomes without exposing gateway messages

**Change:** Recognize rate limiting without adding hidden retries.

The additive httpDisposition field classifies the final numeric status. It does not follow redirects, retry automatically or assume the reason for a server policy. Existing protocol codes are unchanged.

[Executable case 7](../tests/scenarios/120-connect-disposition.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 120 -CaseNumber 7
```
