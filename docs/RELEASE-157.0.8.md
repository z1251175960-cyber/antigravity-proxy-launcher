# Release v157.0.8

## Fix meaningful whitespace loss and share the process argument renderer

**Regression:** Reject excessive argument counts without allocating a rendered command.

Preview and process construction use one renderer. It preserves the raw argument tail, puts necessary switches before the caller arguments and checks a lower bound before quoting a large list. Exact size is available only when all required paths and proxy text are supplied.

[Executable case 8](../tests/scenarios/157-render-command.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 157 -CaseNumber 8
```
