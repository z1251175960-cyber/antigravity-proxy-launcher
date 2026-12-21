# Release v85.0.7

## Fix size checks and decoding on the same opened file

**Regression:** Reject incomplete UTF-8 and UTF-16 instead of inserting replacement characters.

The file handle used for the length check also supplies the bytes. Short reads are retried; input limits are in bytes, not characters. UTF-8 is the default and a byte-order mark selects a Unicode encoding.

[Executable case 7](../tests/scenarios/085-bounded-files.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 85 -CaseNumber 7
```
