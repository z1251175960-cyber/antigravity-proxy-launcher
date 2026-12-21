# Release v155.0.4

## Pair offline warning codes with concrete remediation hints

**Change:** Explain the PAC conflict without returning the PAC URL.

The field warningCodes stays compatible. Each warningDetails item pairs a stable code with instructions that never embed profile values. Warnings do not invalidate the profile by default.

[Executable case 4](../tests/scenarios/155-warning-advice.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 155 -CaseNumber 4
```
