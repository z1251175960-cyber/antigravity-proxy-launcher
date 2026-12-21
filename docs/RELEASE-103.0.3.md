# Release v103.0.3

## Fix disabled and malformed Windows proxy settings participating in discovery

**Regression:** Fail closed on null, unknown and composite enable flags.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 3](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 3
```
