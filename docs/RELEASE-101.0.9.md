# Release v101.0.9

## Support per-launch NO_PROXY additions and explicit clearing

**Change:** Do not reinterpret a bad file as valid when the CLI hides its problematic setting.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 9](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 9
```
