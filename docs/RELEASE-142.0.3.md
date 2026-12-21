# Release v142.0.3

## Share explicit portable file mappings between packaging and verification

**Regression:** Verify all mapped runtime sources exist and fit the package size policy.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 3](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 3
```
