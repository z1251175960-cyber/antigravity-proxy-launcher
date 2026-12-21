# Release v157.0.9

## Fix meaningful whitespace loss and share the process argument renderer

**Regression:** Keep literal bracket characters in the process working directory.

Preview and process construction use one renderer. It preserves the raw argument tail, puts necessary switches before the caller arguments and checks a lower bound before quoting a large list. Exact size is available only when all required paths and proxy text are supplied.

[Executable case 9](../tests/scenarios/157-render-command.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 157 -CaseNumber 9
```
