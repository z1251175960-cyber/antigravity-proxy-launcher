# Release v157.0.1

## Fix meaningful whitespace loss and share the process argument renderer

**Fix:** Preserve Unicode whitespace that is not a Windows argument separator.

Preview and process construction use one renderer. It preserves the raw argument tail, puts necessary switches before the caller arguments and checks a lower bound before quoting a large list. Exact size is available only when all required paths and proxy text are supplied.

[Executable case 1](../tests/scenarios/157-render-command.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 157 -CaseNumber 1
```
