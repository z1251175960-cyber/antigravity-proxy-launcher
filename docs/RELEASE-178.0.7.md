# Release v178.0.7

## Catch impossible command sizes during offline checks and give safe next steps

**Regression:** Differentiate argument conflicts from malformed JSON list input.

ConfigOnly and PlanOnly now check rendered UTF-16 size, including quoting and automatically added switches. An unresolved app or proxy makes the count a lower bound. PlanOnly JSON errors include a stable context and a hint, never a rejected path, argument or endpoint.

[Executable case 7](../tests/scenarios/178-plan-errors.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 178 -CaseNumber 7
```
