# Release v131.0.6

## Return structured input errors from the JSON diagnostic command

**Regression:** Classify an excessive probe timeout without calling discovery.

Invalid endpoint or timeout settings never trigger discovery or HTTP requests. JSON callers receive a static, sanitized error envelope and exit status 1. Interactive validation still throws.

[Executable case 6](../tests/scenarios/131-diagnostic-errors.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 131 -CaseNumber 6
```
