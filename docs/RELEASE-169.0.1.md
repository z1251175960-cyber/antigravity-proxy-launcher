# Release v169.0.1

## Create independent Windows shortcuts for selected profiles

**Change:** Create a verified profile-aware shortcut without embedding its endpoint or pinning its app.

With `install-auto.ps1 -ConfigPath <profile.json> -ShortcutName Team.lnk` the shortcut points at that profile, not a copy of its values. Edits apply on the next launch. Use different names for different profiles. Without ConfigPath, the original shortcut continues to force Auto.

[Executable case 1](../tests/scenarios/169-install-profile.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 169 -CaseNumber 1
```
