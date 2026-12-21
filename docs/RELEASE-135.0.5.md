# Release v135.0.5

## Fix shortcut backup lists including unrelated files and missing previews

**Regression:** Do not list a directory that happens to occupy a backup name.

Enumerate the exact .bak and .bak.1 through .bak.1000 names used by the installer. Numeric order shows allocation slots, not modification time. Inspection does not modify the backup files.

[Executable case 5](../tests/scenarios/135-backup-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 135 -CaseNumber 5
```
