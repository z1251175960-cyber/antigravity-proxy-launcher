# Release v165.0.8

## Fix profile origin reporting when files change during validation

**Regression:** Do not report an override for an option absent from the file.

The status command records which settings were loaded, which were explicitly overridden and the path seen during that read. It no longer infers a successful load from a second path lookup after probing. Shareable output omits the paths and field lists.

[Executable case 8](../tests/scenarios/165-status-origin.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 165 -CaseNumber 8
```
