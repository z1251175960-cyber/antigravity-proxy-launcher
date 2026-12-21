# Release v134.0.1

## Support non-desktop shortcut locations with literal Windows filename checks

**Change:** Resolve a literal non-desktop directory and bracketed shortcut name.

Install, inspect and uninstall accept the same existing -ShortcutDirectory. The desktop remains the default. [Windows reserved names](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file) and directory components cannot serve as shortcut names.

[Executable case 1](../tests/scenarios/134-shortcut-directory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 134 -CaseNumber 1
```
