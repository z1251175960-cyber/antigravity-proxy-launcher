# Release v149.0.8

## Prevent a manifest output from overwriting unrelated data

**Regression:** Exclude an in-tree literal destination on both first generation and replay.

Write to a new JSON path, preferably outside the checkout. An identical deterministic rerun is a no-op; changed content, arbitrary JSON, launcher configuration paths and Git metadata are not overwritten. Choose a fresh name for timestamped runs.

[Executable case 8](../tests/scenarios/149-manifest-publish.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 149 -CaseNumber 8
```
