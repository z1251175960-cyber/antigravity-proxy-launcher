# Release v146.0.8

## Stage and verify a portable build before revealing its final name

**Regression:** Apply the aggregate byte budget to source files even when compression would hide the overage.

Builds now cap actual member reads, limit the aggregate, compare the on-disk ZIP with the in-memory digest and trusted sources, then rename without replacing a concurrent output. Observer processes should only consume the final filename.

[Executable case 8](../tests/scenarios/146-publish-zip.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 146 -CaseNumber 8
```
