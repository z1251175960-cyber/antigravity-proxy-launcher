# Release v85.0.3

## Fix size checks and decoding on the same opened file

**Regression:** Count UTF-8 bytes rather than decoded characters at the safety boundary.

The file handle used for the length check also supplies the bytes. Short reads are retried; input limits are in bytes, not characters. UTF-8 is the default and a byte-order mark selects a Unicode encoding.

[Executable case 3](../tests/scenarios/085-bounded-files.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 85 -CaseNumber 3
```
