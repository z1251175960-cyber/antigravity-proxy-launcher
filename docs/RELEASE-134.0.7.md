# Release v134.0.7

## Support non-desktop shortcut locations with literal Windows filename checks

**Regression:** Keep Windows separators and drive syntax out of the shortcut name.

Install, inspect and uninstall accept the same existing -ShortcutDirectory. The desktop remains the default. [Windows reserved names](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file) and directory components cannot serve as shortcut names.

[Executable case 7](../tests/scenarios/134-shortcut-directory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 134 -CaseNumber 7
```
