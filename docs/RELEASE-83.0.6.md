# Release v83.0.6

## Fix host-dependent JSON argument parsing

**Regression:** Reject isolated surrogate halves without echoing the original argument.

Only a JSON array of strings is accepted. Windows PowerShell and PowerShell 7 must agree on quoting, Unicode, whitespace and literal date-like strings; no parser excerpt is emitted.

[Executable case 6](../tests/scenarios/083-json-arguments.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 83 -CaseNumber 6
```
