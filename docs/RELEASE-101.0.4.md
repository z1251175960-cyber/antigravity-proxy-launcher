# Release v101.0.4

## Support per-launch NO_PROXY additions and explicit clearing

**Regression:** Ignore a profile entirely on request while accepting a per-launch addition.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 4](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 4
```
