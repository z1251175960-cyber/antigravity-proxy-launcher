# Release v136.0.7

## Return verified creation and no-write preview results as JSON

**Regression:** Skip occupied backup slots in a replacement preview.

Use install-auto.ps1 -ShortcutDirectory <existing folder> -WhatIf -AsJson to preview creation and replacement. App lookup stays optional during a preview; an explicit path is checked. Successful creation is verified by reopening the link.

[Executable case 7](../tests/scenarios/136-install-preview.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 136 -CaseNumber 7
```
