# Release v131.0.9

## Return structured input errors from the JSON diagnostic command

**Regression:** Accept timeout boundary values while retaining route skip information.

Invalid endpoint or timeout settings never trigger discovery or HTTP requests. JSON callers receive a static, sanitized error envelope and exit status 1. Interactive validation still throws.

[Executable case 9](../tests/scenarios/131-diagnostic-errors.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 131 -CaseNumber 9
```
