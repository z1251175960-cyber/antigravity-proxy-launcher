# Release v158.0.5

## Preview the launch command without looking up an app or opening a connection

**Regression:** Preserve deliberately empty command-line lists over nonempty profile arguments.

Run `.\scripts\Start-AntigravityWithCurrentProxy.ps1 -PlanOnly -AsJson`. This checks merged input syntax and rendering only. It returns flags and counts without paths or argument values. The command length is unknown when a missing executable path or automatic proxy selection still affects the command line.

[Executable case 5](../tests/scenarios/158-offline-plan.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 158 -CaseNumber 5
```
