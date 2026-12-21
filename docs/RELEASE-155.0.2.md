# Release v155.0.2

## Pair offline warning codes with concrete remediation hints

**Change:** Recommend consolidating repeated Chromium bypass options.

The field warningCodes stays compatible. Each warningDetails item pairs a stable code with instructions that never embed profile values. Warnings do not invalidate the profile by default.

[Executable case 2](../tests/scenarios/155-warning-advice.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 155 -CaseNumber 2
```
