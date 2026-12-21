# Release v138.0.1

## Verify a staged Windows shortcut before publishing it

**Change:** Publish a new verified link with no leftover staging file.

Create a fresh shortcut in the target folder and check its exact command before replacing anything. Preserve prior bytes in a non-overwriting backup. Filesystems without replace support fail rather than deleting the existing link.

[Executable case 1](../tests/scenarios/138-staged-shortcut.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 138 -CaseNumber 1
```
