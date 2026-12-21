# Release v85.0.4

## Fix size checks and decoding on the same opened file

**Regression:** Remove a single UTF-8 byte-order mark but keep a second content marker.

The file handle used for the length check also supplies the bytes. Short reads are retried; input limits are in bytes, not characters. UTF-8 is the default and a byte-order mark selects a Unicode encoding.

[Executable case 4](../tests/scenarios/085-bounded-files.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 85 -CaseNumber 4
```
