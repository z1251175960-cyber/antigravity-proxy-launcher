# Release v155.0.9

## Pair offline warning codes with concrete remediation hints

**Change:** Identify the child environment setting behind a wildcard bypass.

The field warningCodes stays compatible. Each warningDetails item pairs a stable code with instructions that never embed profile values. Warnings do not invalidate the profile by default.

[Executable case 9](../tests/scenarios/155-warning-advice.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 155 -CaseNumber 9
```
