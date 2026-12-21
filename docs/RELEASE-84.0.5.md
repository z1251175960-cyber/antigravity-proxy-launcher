# Release v84.0.5

## Fix ambiguous and host-specific settings documents

**Regression:** Separate real JSON comments from comment-like text inside values.

A launcher configuration is a single object, not executable PowerShell or a general JSON document. Repeated keys are rejected before applying overrides. A key is compared after JSON escape decoding and without regard to case.

[Executable case 5](../tests/scenarios/084-settings-grammar.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 84 -CaseNumber 5
```
