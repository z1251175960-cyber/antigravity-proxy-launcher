# Release v87.0.4

## Validate the full Windows command line before starting the process

**Regression:** Include both Chromium switches in the final process budget.

The length budget covers the quoted executable, optional separator, rendered arguments, injected Chromium switches and terminating NUL. A rejection reports the category without printing the arguments. See [CreateProcessW](https://learn.microsoft.com/windows/win32/api/processthreadsapi/nf-processthreadsapi-createprocessw).

[Executable case 4](../tests/scenarios/087-command-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 87 -CaseNumber 4
```
