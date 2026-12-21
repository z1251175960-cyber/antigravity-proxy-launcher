# Release v173.0.6

## Fix repository health reports that could print credentials from Git URLs

**Regression:** Anchor the GitHub authority rather than accepting suffix and prefix lookalikes.

Repository health now displays only basic HTTPS or Git SSH URLs on github.com. All other configured remote strings are replaced by a neutral label. This is a local view of configured remotes, not a fetch or proof of remote access.

[Executable case 6](../tests/scenarios/173-remote-privacy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 173 -CaseNumber 6
```
