# Release v121.0.8

## Fix launcher issues being classified as unrelated proxy failures

**Regression:** Prevent server-provided text from changing the failure class of an unknown status.

Machine-readable codes distinguish app startup problems from network failures. A bracketed protocol code wins over conflicting free-form detail; do not parse platform-specific error strings.

[Executable case 8](../tests/scenarios/121-error-precedence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 121 -CaseNumber 8
```
