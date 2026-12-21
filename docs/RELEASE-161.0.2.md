# Release v161.0.2

## Control bypass inheritance in both runtime commands

**Regression:** Honor the process-only choice in actual start info.

Pass `-NoProxySource All|Process|Windows|None` when launching or checking status. Startup, status and preview share the same policy. This affects only child NO_PROXY and no_proxy; it never changes the parent process, the Windows registry, discovery or Chromium switches.

[Executable case 2](../tests/scenarios/161-inheritance-cli.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 161 -CaseNumber 2
```
