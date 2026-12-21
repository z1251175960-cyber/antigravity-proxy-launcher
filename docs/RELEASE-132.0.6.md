# Release v132.0.6

## Fix path disclosure and unsafe executable lookup in explicit app selection

**Regression:** Reject control characters before any provider call.

Check the whole Windows path and final filename before a filesystem lookup. Missing or invalid paths do not appear in error messages. This verifies location and filename only, not the executable publisher.

[Executable case 6](../tests/scenarios/132-executable-path.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 132 -CaseNumber 6
```
