# Release v103.0.8

## Fix disabled and malformed Windows proxy settings participating in discovery

**Regression:** Prefer an explicitly typed endpoint over the Windows protocol label.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 8](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 8
```
