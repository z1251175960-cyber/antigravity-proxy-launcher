# Release v140.0.6

## Use the launched process handle and a monotonic startup deadline

**Regression:** Wait for a later window observation without busy polling.

The launcher observes the process it actually started. A skipped window check still verifies that the process has not already exited. Timeout and observation errors never terminate an application.

[Executable case 6](../tests/scenarios/140-startup-observation.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 140 -CaseNumber 6
```
