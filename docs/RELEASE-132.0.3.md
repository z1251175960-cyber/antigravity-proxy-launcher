# Release v132.0.3

## Fix path disclosure and unsafe executable lookup in explicit app selection

**Regression:** Permit canonical Windows paths using either slash style.

Check the whole Windows path and final filename before a filesystem lookup. Missing or invalid paths do not appear in error messages. This verifies location and filename only, not the executable publisher.

[Executable case 3](../tests/scenarios/132-executable-path.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 132 -CaseNumber 3
```
