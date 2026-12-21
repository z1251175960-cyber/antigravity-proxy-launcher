# Release v173.0.8

## Fix repository health reports that could print credentials from Git URLs

**Regression:** Reject multiple records and control characters as one unsafe display value.

Repository health now displays only basic HTTPS or Git SSH URLs on github.com. All other configured remote strings are replaced by a neutral label. This is a local view of configured remotes, not a fetch or proof of remote access.

[Executable case 8](../tests/scenarios/173-remote-privacy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 173 -CaseNumber 8
```
