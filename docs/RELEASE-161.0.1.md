# Release v161.0.1

## Control bypass inheritance in both runtime commands

**Change:** Keep both NO_PROXY name variants isolated in a new process environment.

Pass `-NoProxySource All|Process|Windows|None` when launching or checking status. Startup, status and preview share the same policy. This affects only child NO_PROXY and no_proxy; it never changes the parent process, the Windows registry, discovery or Chromium switches.

[Executable case 1](../tests/scenarios/161-inheritance-cli.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 161 -CaseNumber 1
```
