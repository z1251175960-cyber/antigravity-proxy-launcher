# Release v85.0.6

## Fix size checks and decoding on the same opened file

**Change:** Prefer a four-byte Unicode signature over its UTF-16 prefix.

The file handle used for the length check also supplies the bytes. Short reads are retried; input limits are in bytes, not characters. UTF-8 is the default and a byte-order mark selects a Unicode encoding.

[Executable case 6](../tests/scenarios/085-bounded-files.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 85 -CaseNumber 6
```
