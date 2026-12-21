# Release v171.0.4

## Restore a recognized shortcut command from an archived slot

**Regression:** Reject missing, empty and irregular backup slots before staging anything.

Inspect the backup details, then use `install-auto.ps1 -RestoreBackupIndex 0 -ExpectedBackupSha256 <hex> -WhatIf -AsJson` with the same shortcut name and directory. Actual restore requires a free destination, checks ownership, creates a fresh shortcut with the original launcher arguments and keeps the backup. Dry runs do not open the link or claim ownership. Custom icons and hotkeys are not restored.

[Executable case 4](../tests/scenarios/171-restore-shortcut.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 171 -CaseNumber 4
```
