# Release v83.0.4

## Fix host-dependent JSON argument parsing

**Regression:** Preserve literal date syntax and its original timezone spelling.

Only a JSON array of strings is accepted. Windows PowerShell and PowerShell 7 must agree on quoting, Unicode, whitespace and literal date-like strings; no parser excerpt is emitted.

[Executable case 4](../tests/scenarios/083-json-arguments.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 83 -CaseNumber 4
```
