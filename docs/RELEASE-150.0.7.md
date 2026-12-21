# Release v150.0.7

## Compare inventories without opening any filenames from a reference

**Regression:** Reject path traversal, host paths and separators that break digest framing.

The comparison uses exact path case and ordinal ordering. Byte-count changes and equal-size content edits both count as changes; moves appear as removals and additions. Path lists require explicit opt-in.

[Executable case 7](../tests/scenarios/150-manifest-delta.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 150 -CaseNumber 7
```
