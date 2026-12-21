# Release v84.0.3

## Fix ambiguous and host-specific settings documents

**Regression:** Compare escaped configuration names after decoding Unicode escapes.

A launcher configuration is a single object, not executable PowerShell or a general JSON document. Repeated keys are rejected before applying overrides. A key is compared after JSON escape decoding and without regard to case.

[Executable case 3](../tests/scenarios/084-settings-grammar.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 84 -CaseNumber 3
```
