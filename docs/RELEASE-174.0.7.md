# Release v174.0.7

## Make checkout health distinguish local refs, root validity and origin state

**Regression:** Detect a local commit ahead of the cached fork and upstream refs.

Health reads local tracking refs, never the network. A local branch named origin/main no longer masquerades as a tracking ref. Reports distinguish unknown origin state from divergence and count untracked files individually. Only three-part version tags participate in latestTag.

[Executable case 7](../tests/scenarios/174-checkout-health.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 174 -CaseNumber 7
```
