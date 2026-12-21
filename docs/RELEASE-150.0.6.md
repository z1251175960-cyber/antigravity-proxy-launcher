# Release v150.0.6

## Compare inventories without opening any filenames from a reference

**Regression:** Require strictly increasing paths rather than silently taking the last duplicate.

The comparison uses exact path case and ordinal ordering. Byte-count changes and equal-size content edits both count as changes; moves appear as removals and additions. Path lists require explicit opt-in.

[Executable case 6](../tests/scenarios/150-manifest-delta.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 150 -CaseNumber 6
```
