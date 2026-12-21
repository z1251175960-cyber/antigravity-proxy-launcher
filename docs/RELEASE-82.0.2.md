# Release v82.0.2

## Fix proxy switch detection in raw Windows argument strings

**Regression:** Keep the bypass rules when a quoted description resembles a bypass switch.

The launcher inspects complete argument tokens, not arbitrary substrings. The original command line is retained for Windows process creation; only missing Chromium switches are prepended.

[Executable case 2](../tests/scenarios/082-windows-switches.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 82 -CaseNumber 2
```
