# Release v132.0.4

## Fix path disclosure and unsafe executable lookup in explicit app selection

**Regression:** Validate UNC structure without contacting a share.

Check the whole Windows path and final filename before a filesystem lookup. Missing or invalid paths do not appear in error messages. This verifies location and filename only, not the executable publisher.

[Executable case 4](../tests/scenarios/132-executable-path.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 132 -CaseNumber 4
```
