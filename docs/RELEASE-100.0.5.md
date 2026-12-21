# Release v100.0.5

## Add profile-specific bypass rules to the child environment

**Regression:** Reject null, numeric and boolean bypass fields instead of converting them to text.

AdditionalNoProxy is a comma- or semicolon-separated string added to inherited, Windows and loopback rules. It is not a Chromium flag. The setting only affects the launched process and its descendants.

[Executable case 5](../tests/scenarios/100-additional-no-proxy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 100 -CaseNumber 5
```
