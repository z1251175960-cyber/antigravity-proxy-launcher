# Release v120.0.1

## Explain HTTP CONNECT outcomes without exposing gateway messages

**Change:** Expose a disposition for successful responses and proxy authentication refusals.

The additive httpDisposition field classifies the final numeric status. It does not follow redirects, retry automatically or assume the reason for a server policy. Existing protocol codes are unchanged.

[Executable case 1](../tests/scenarios/120-connect-disposition.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 120 -CaseNumber 1
```
