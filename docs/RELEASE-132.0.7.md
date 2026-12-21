# Release v132.0.7

## Fix path disclosure and unsafe executable lookup in explicit app selection

**Regression:** Reject command tails, alternate filenames and alternate data streams.

Check the whole Windows path and final filename before a filesystem lookup. Missing or invalid paths do not appear in error messages. This verifies location and filename only, not the executable publisher.

[Executable case 7](../tests/scenarios/132-executable-path.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 132 -CaseNumber 7
```
