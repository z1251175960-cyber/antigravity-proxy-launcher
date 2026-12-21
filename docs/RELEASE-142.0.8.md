# Release v142.0.8

## Share explicit portable file mappings between packaging and verification

**Regression:** Distinguish a directory named like a runtime file from a real file.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 8](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 8
```
