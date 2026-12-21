# Release v162.0.8

## Persist NO_PROXY source selection in a profile

**Regression:** Prefer an explicitly supplied default over the file on status as well as startup.

Set `"NoProxySource":"None"` for an isolated profile. The default is All; Process and Windows keep only those sources. A command-line setting overrides the profile. ConfigOnly validates the choice without accessing the sources.

[Executable case 8](../tests/scenarios/162-profile-inheritance.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 162 -CaseNumber 8
```
