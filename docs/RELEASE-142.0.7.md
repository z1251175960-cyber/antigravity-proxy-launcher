# Release v142.0.7

## Share explicit portable file mappings between packaging and verification

**Regression:** Reject an empty package input before it can become a zero-byte ZIP entry.

The 12-file runtime package is independent of repository size. Each source entry is required, regular and nonempty. Linked source paths and per-entry growth beyond two MiB are rejected.

[Executable case 7](../tests/scenarios/142-package-map.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 142 -CaseNumber 7
```
