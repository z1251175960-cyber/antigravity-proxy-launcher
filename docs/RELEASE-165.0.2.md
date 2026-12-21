# Release v165.0.2

## Fix profile origin reporting when files change during validation

**Regression:** Keep hidden profiles loaded even without a successful Resolve-Path call.

The status command records which settings were loaded, which were explicitly overridden and the path seen during that read. It no longer infers a successful load from a second path lookup after probing. Shareable output omits the paths and field lists.

[Executable case 2](../tests/scenarios/165-status-origin.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 165 -CaseNumber 2
```
