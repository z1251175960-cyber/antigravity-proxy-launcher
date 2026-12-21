# Release v131.0.1

## Return structured input errors from the JSON diagnostic command

**Change:** Return parseable endpoint errors instead of a stack trace on JSON requests.

Invalid endpoint or timeout settings never trigger discovery or HTTP requests. JSON callers receive a static, sanitized error envelope and exit status 1. Interactive validation still throws.

[Executable case 1](../tests/scenarios/131-diagnostic-errors.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 131 -CaseNumber 1
```
