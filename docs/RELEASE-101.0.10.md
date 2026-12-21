# Release v101.0.10

## Support per-launch NO_PROXY additions and explicit clearing

**Regression:** Prove that transient changes do not rewrite the underlying JSON profile.

Pass -AdditionalNoProxy to the launcher or runtime status. An empty argument clears only the profile contribution. An invalid input fails before proxy discovery and is never echoed.

[Executable case 10](../tests/scenarios/101-bypass-overrides.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 101 -CaseNumber 10
```
