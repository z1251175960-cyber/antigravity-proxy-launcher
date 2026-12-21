# Release v170.0.8

## Inspect individual shortcut backup slots and their digests

**Regression:** Retain stable numeric order across gaps, including the unnumbered original.

Use `Get-ShortcutMetadata.ps1 -IncludeBackupDetails -AsJson` before restoring. Slot 0 is .bak, slot N is .bak.N. The report distinguishes unreadable, empty and oversized backups. Readable does not imply ownership; it only confirms a file can be hashed.

[Executable case 8](../tests/scenarios/170-backup-details.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 170 -CaseNumber 8
```
