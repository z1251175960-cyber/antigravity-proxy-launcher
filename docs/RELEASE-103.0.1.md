# Release v103.0.1

## Fix disabled and malformed Windows proxy settings participating in discovery

**Fix:** Interpret the string zero as disabled rather than truthy.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 1](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 1
```
