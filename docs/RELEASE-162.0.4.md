# Release v162.0.4

## Persist NO_PROXY source selection in a profile

**Regression:** Require a real JSON string rather than booleans, integers or null.

Set `"NoProxySource":"None"` for an isolated profile. The default is All; Process and Windows keep only those sources. A command-line setting overrides the profile. ConfigOnly validates the choice without accessing the sources.

[Executable case 4](../tests/scenarios/162-profile-inheritance.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 162 -CaseNumber 4
```
