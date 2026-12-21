# Release v85.0.9

## Fix size checks and decoding on the same opened file

**Regression:** Release a read handle after a decoder failure and allow an immediate rewrite.

The file handle used for the length check also supplies the bytes. Short reads are retried; input limits are in bytes, not characters. UTF-8 is the default and a byte-order mark selects a Unicode encoding.

[Executable case 9](../tests/scenarios/085-bounded-files.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 85 -CaseNumber 9
```
