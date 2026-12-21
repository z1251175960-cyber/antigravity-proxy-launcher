# Release v120.0.4

## Explain HTTP CONNECT outcomes without exposing gateway messages

**Change:** Differentiate a policy refusal from missing proxy authentication.

The additive httpDisposition field classifies the final numeric status. It does not follow redirects, retry automatically or assume the reason for a server policy. Existing protocol codes are unchanged.

[Executable case 4](../tests/scenarios/120-connect-disposition.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 120 -CaseNumber 4
```
