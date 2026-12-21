# Release v138.0.5

## Verify a staged Windows shortcut before publishing it

**Regression:** Keep an unknown prior file recoverable even if it was not a readable shortcut.

Create a fresh shortcut in the target folder and check its exact command before replacing anything. Preserve prior bytes in a non-overwriting backup. Filesystems without replace support fail rather than deleting the existing link.

[Executable case 5](../tests/scenarios/138-staged-shortcut.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 138 -CaseNumber 5
```
