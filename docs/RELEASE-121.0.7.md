# Release v121.0.7

## Fix launcher issues being classified as unrelated proxy failures

**Change:** Do not classify an unrelated substring as an SSL or timeout event.

Machine-readable codes distinguish app startup problems from network failures. A bracketed protocol code wins over conflicting free-form detail; do not parse platform-specific error strings.

[Executable case 7](../tests/scenarios/121-error-precedence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 121 -CaseNumber 7
```
