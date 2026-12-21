# Release v82.0.9

## Fix proxy switch detection in raw Windows argument strings

**Regression:** Round-trip empty arguments and trailing slashes through the Windows renderer.

The launcher inspects complete argument tokens, not arbitrary substrings. The original command line is retained for Windows process creation; only missing Chromium switches are prepended.

[Executable case 9](../tests/scenarios/082-windows-switches.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 82 -CaseNumber 9
```
