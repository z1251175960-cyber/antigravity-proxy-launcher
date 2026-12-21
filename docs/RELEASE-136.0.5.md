# Release v136.0.5

## Return verified creation and no-write preview results as JSON

**Regression:** Require an opt-in before replacing any existing shortcut.

Use install-auto.ps1 -ShortcutDirectory <existing folder> -WhatIf -AsJson to preview creation and replacement. App lookup stays optional during a preview; an explicit path is checked. Successful creation is verified by reopening the link.

[Executable case 5](../tests/scenarios/136-install-preview.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 136 -CaseNumber 5
```
