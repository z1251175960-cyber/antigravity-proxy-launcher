# Release v121.0.9

## Fix launcher issues being classified as unrelated proxy failures

**Change:** Handle the raw argument conflict consistently with the CLI conflict.

Machine-readable codes distinguish app startup problems from network failures. A bracketed protocol code wins over conflicting free-form detail; do not parse platform-specific error strings.

[Executable case 9](../tests/scenarios/121-error-precedence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 121 -CaseNumber 9
```
