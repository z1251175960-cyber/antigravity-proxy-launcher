# Release v131.0.3

## Return structured input errors from the JSON diagnostic command

**Regression:** Report a zero request timeout as a settings problem rather than endpoint latency.

Invalid endpoint or timeout settings never trigger discovery or HTTP requests. JSON callers receive a static, sanitized error envelope and exit status 1. Interactive validation still throws.

[Executable case 3](../tests/scenarios/131-diagnostic-errors.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 131 -CaseNumber 3
```
