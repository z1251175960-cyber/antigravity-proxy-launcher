# Release v142.0.5

## Share explicit portable file mappings between packaging and verification

**Regression:** Reject case-only entry aliases and noncanonical ZIP separators.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 5](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 5
```
