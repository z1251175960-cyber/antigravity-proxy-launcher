# Release v98.0.1

## Fix unsafe control characters in inherited bypass entries

**Fix:** Do not turn a newline-terminated wildcard into an active bypass.

Environment and Windows bypass values share a tokenizer. Invalid entries are ignored independently. Loopback defaults remain enabled and no persistent environment settings are modified.

[Executable case 1](../tests/scenarios/098-bypass-environment.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 98 -CaseNumber 1
```
