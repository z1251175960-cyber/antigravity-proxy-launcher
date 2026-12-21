# Release v121.0.1

## Fix launcher issues being classified as unrelated proxy failures

**Fix:** Prioritize application lookup over timeout words in a path.

Machine-readable codes distinguish app startup problems from network failures. A bracketed protocol code wins over conflicting free-form detail; do not parse platform-specific error strings.

[Executable case 1](../tests/scenarios/121-error-precedence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 121 -CaseNumber 1
```
