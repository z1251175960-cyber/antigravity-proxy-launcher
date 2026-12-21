# Release v135.0.1

## Fix shortcut backup lists including unrelated files and missing previews

**Fix:** Treat brackets and regex punctuation in the shortcut name as literal characters.

Enumerate the exact .bak and .bak.1 through .bak.1000 names used by the installer. Numeric order shows allocation slots, not modification time. Inspection does not modify the backup files.

[Executable case 1](../tests/scenarios/135-backup-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 135 -CaseNumber 1
```
