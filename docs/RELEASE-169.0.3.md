# Release v169.0.3

## Create independent Windows shortcuts for selected profiles

**Regression:** Expose profile pin presence in metadata without revealing the command.

With `install-auto.ps1 -ConfigPath <profile.json> -ShortcutName Team.lnk` the shortcut points at that profile, not a copy of its values. Edits apply on the next launch. Use different names for different profiles. Without ConfigPath, the original shortcut continues to force Auto.

[Executable case 3](../tests/scenarios/169-install-profile.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 169 -CaseNumber 3
```
