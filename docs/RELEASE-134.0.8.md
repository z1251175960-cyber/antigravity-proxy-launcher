# Release v134.0.8

## Support non-desktop shortcut locations with literal Windows filename checks

**Regression:** Use the exact requested folder for metadata even if the shortcut is absent.

Install, inspect and uninstall accept the same existing -ShortcutDirectory. The desktop remains the default. [Windows reserved names](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file) and directory components cannot serve as shortcut names.

[Executable case 8](../tests/scenarios/134-shortcut-directory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 134 -CaseNumber 8
```
