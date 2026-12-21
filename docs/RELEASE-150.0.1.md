# Release v150.0.1

## Compare inventories without opening any filenames from a reference

**Change:** Recognize an unchanged file list and keep empty detail fields as arrays.

The comparison uses exact path case and ordinal ordering. Byte-count changes and equal-size content edits both count as changes; moves appear as removals and additions. Path lists require explicit opt-in.

[Executable case 1](../tests/scenarios/150-manifest-delta.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 150 -CaseNumber 1
```
