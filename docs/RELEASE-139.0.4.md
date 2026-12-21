# Release v139.0.4

## Offer reversible removal of a verified project shortcut

**Regression:** Leave an unrelated shortcut unchanged even when archiving was requested.

Use uninstall-auto.ps1 -Archive to move an owned link to its next free backup name, or add -WhatIf -AsJson to preview. No backup is automatically restored or overwritten. Only use the same launcher directory that originally created the link.

[Executable case 4](../tests/scenarios/139-shortcut-archive.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 139 -CaseNumber 4
```
