# Release v87.0.3

## Validate the full Windows command line before starting the process

**Regression:** Permit the exact command line budget and reject the next character.

The length budget covers the quoted executable, optional separator, rendered arguments, injected Chromium switches and terminating NUL. A rejection reports the category without printing the arguments. See [CreateProcessW](https://learn.microsoft.com/windows/win32/api/processthreadsapi/nf-processthreadsapi-createprocessw).

[Executable case 3](../tests/scenarios/087-command-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 87 -CaseNumber 3
```
