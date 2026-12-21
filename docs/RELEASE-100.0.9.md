# Release v100.0.9

## Add profile-specific bypass rules to the child environment

**Regression:** Keep environment bypass settings out of the Chromium argument list.

AdditionalNoProxy is a comma- or semicolon-separated string added to inherited, Windows and loopback rules. It is not a Chromium flag. The setting only affects the launched process and its descendants.

[Executable case 9](../tests/scenarios/100-additional-no-proxy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 100 -CaseNumber 9
```
