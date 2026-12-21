# Release v155.0.8

## Pair offline warning codes with concrete remediation hints

**Change:** Explain the precedence of an explicit bypass argument.

The field warningCodes stays compatible. Each warningDetails item pairs a stable code with instructions that never embed profile values. Warnings do not invalidate the profile by default.

[Executable case 8](../tests/scenarios/155-warning-advice.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 155 -CaseNumber 8
```
