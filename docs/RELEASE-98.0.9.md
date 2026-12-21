# Release v98.0.9

## Fix unsafe control characters in inherited bypass entries

**Change:** Keep inherited settings usable if the Windows registry cannot be read.

Environment and Windows bypass values share a tokenizer. Invalid entries are ignored independently. Loopback defaults remain enabled and no persistent environment settings are modified.

[Executable case 9](../tests/scenarios/098-bypass-environment.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 98 -CaseNumber 9
```
