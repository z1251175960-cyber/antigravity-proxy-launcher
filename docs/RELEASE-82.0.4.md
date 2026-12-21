# Release v82.0.4

## Fix proxy switch detection in raw Windows argument strings

**Regression:** Recognize quoted bypass tokens without injecting a second copy.

The launcher inspects complete argument tokens, not arbitrary substrings. The original command line is retained for Windows process creation; only missing Chromium switches are prepended.

[Executable case 4](../tests/scenarios/082-windows-switches.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 82 -CaseNumber 4
```
