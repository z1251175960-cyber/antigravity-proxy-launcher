# Release v170.0.5

## Inspect individual shortcut backup slots and their digests

**Regression:** Avoid reading arbitrary large files that happen to have a backup name.

Use `Get-ShortcutMetadata.ps1 -IncludeBackupDetails -AsJson` before restoring. Slot 0 is .bak, slot N is .bak.N. The report distinguishes unreadable, empty and oversized backups. Readable does not imply ownership; it only confirms a file can be hashed.

[Executable case 5](../tests/scenarios/170-backup-details.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 170 -CaseNumber 5
```
