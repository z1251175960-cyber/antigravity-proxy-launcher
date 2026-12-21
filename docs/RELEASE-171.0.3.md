# Release v171.0.3

## Restore a recognized shortcut command from an archived slot

**Regression:** Never restore over a current shortcut even if the archive is still recognized.

Inspect the backup details, then use `install-auto.ps1 -RestoreBackupIndex 0 -ExpectedBackupSha256 <hex> -WhatIf -AsJson` with the same shortcut name and directory. Actual restore requires a free destination, checks ownership, creates a fresh shortcut with the original launcher arguments and keeps the backup. Dry runs do not open the link or claim ownership. Custom icons and hotkeys are not restored.

[Executable case 3](../tests/scenarios/171-restore-shortcut.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 171 -CaseNumber 3
```
