# Release v101.0.1

## Support per-launch NO_PROXY additions and explicit clearing

**Change:** Use the file rules when neither command line supplies a replacement.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 1](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 1
```
