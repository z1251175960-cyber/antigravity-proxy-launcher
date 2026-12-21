# Release v140.0.3

## Use the launched process handle and a monotonic startup deadline

**Regression:** Do not access the native window handle when the check is disabled.

The launcher observes the process it actually started. A skipped window check still verifies that the process has not already exited. Timeout and observation errors never terminate an application.

[Executable case 3](../tests/scenarios/140-startup-observation.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 140 -CaseNumber 3
```
