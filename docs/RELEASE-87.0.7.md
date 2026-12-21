# Release v87.0.7

## Validate the full Windows command line before starting the process

**Regression:** Reject embedded NULs before constructing the child environment.

The length budget covers the quoted executable, optional separator, rendered arguments, injected Chromium switches and terminating NUL. A rejection reports the category without printing the arguments. See [CreateProcessW](https://learn.microsoft.com/windows/win32/api/processthreadsapi/nf-processthreadsapi-createprocessw).

[Executable case 7](../tests/scenarios/087-command-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 87 -CaseNumber 7
```
