# Release v155.0.7

## Pair offline warning codes with concrete remediation hints

**Change:** Explain how to reactivate a bypass list in the file.

The field warningCodes stays compatible. Each warningDetails item pairs a stable code with instructions that never embed profile values. Warnings do not invalidate the profile by default.

[Executable case 7](../tests/scenarios/155-warning-advice.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 155 -CaseNumber 7
```
