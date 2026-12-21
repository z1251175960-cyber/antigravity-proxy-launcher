# Release v165.0.9

## Fix profile origin reporting when files change during validation

**Regression:** Leave origin paths and profile field inventories out of support output.

The status command records which settings were loaded, which were explicitly overridden and the path seen during that read. It no longer infers a successful load from a second path lookup after probing. Shareable output omits the paths and field lists.

[Executable case 9](../tests/scenarios/165-status-origin.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 165 -CaseNumber 9
```
