# Release v103.0.5

## Fix disabled and malformed Windows proxy settings participating in discovery

**Regression:** Do not coerce a registry multi-string into a single proxy URL.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 5](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 5
```
