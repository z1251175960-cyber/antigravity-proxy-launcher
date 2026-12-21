# Release v150.0.10

## Compare inventories without opening any filenames from a reference

**Regression:** Match an independently calculated schema-2 inventory digest with no CRLF.

The comparison uses exact path case and ordinal ordering. Byte-count changes and equal-size content edits both count as changes; moves appear as removals and additions. Path lists require explicit opt-in.

[Executable case 10](../tests/scenarios/150-manifest-delta.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 150 -CaseNumber 10
```
