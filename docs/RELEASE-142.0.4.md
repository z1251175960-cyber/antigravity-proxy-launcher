# Release v142.0.4

## Share explicit portable file mappings between packaging and verification

**Regression:** Do not expose user settings even when a local profile exists beside the package inputs.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 4](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 4
```
