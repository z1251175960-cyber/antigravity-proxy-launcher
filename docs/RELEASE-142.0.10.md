# Release v142.0.10

## Share explicit portable file mappings between packaging and verification

**Regression:** Keep one caller from leaking local map edits into a later package.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 10](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 10
```
