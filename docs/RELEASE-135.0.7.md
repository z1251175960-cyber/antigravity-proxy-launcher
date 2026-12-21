# Release v135.0.7

## Fix shortcut backup lists including unrelated files and missing previews

**Regression:** Include hidden backups without changing their attributes.

Enumerate the exact .bak and .bak.1 through .bak.1000 names used by the installer. Numeric order shows allocation slots, not modification time. Inspection does not modify the backup files.

[Executable case 7](../tests/scenarios/135-backup-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 135 -CaseNumber 7
```
