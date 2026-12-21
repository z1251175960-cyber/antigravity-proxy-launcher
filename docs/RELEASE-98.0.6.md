# Release v98.0.6

## Fix unsafe control characters in inherited bypass entries

**Regression:** Preserve scoped hosts, network masks and IPv6 without parsing them as URLs.

Environment and Windows bypass values share a tokenizer. Invalid entries are ignored independently. Loopback defaults remain enabled and no persistent environment settings are modified.

[Executable case 6](../tests/scenarios/098-bypass-environment.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 98 -CaseNumber 6
```
