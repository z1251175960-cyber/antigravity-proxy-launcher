# Release v103.0.10

## Fix disabled and malformed Windows proxy settings participating in discovery

**Regression:** Do not print a registry exception or turn it into a candidate.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 10](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 10
```
