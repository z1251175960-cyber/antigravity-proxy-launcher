# Release v101.0.8

## Support per-launch NO_PROXY additions and explicit clearing

**Change:** Show an effective count in validate-only mode against an actual loopback proxy.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 8](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 8
```
