# Release v98.0.4

## Fix unsafe control characters in inherited bypass entries

**Regression:** Filter Unicode line separators before Trim can discard them.

Environment and Windows bypass values share a tokenizer. Invalid entries are ignored independently. Loopback defaults remain enabled and no persistent environment settings are modified.

[Executable case 4](../tests/scenarios/098-bypass-environment.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 98 -CaseNumber 4
```
