# Release v83.0.2

## Fix host-dependent JSON argument parsing

**Regression:** Reject a trailing comma even if the host JSON reader tolerates it.

Only a JSON array of strings is accepted. Windows PowerShell and PowerShell 7 must agree on quoting, Unicode, whitespace and literal date-like strings; no parser excerpt is emitted.

[Executable case 2](../tests/scenarios/083-json-arguments.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 83 -CaseNumber 2
```
