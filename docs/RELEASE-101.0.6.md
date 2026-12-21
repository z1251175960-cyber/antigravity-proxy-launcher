# Release v101.0.6

## Support per-launch NO_PROXY additions and explicit clearing

**Regression:** Keep an invalid bypass from starting discovery or exposing its text.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 6](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 6
```
