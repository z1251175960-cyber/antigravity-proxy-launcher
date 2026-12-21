# Release v103.0.7

## Fix disabled and malformed Windows proxy settings participating in discovery

**Change:** Allow spaces around a protocol assignment without relaxing URL syntax.

Only an enabled ProxyServer string is parsed. A missing enable flag retains existing compatibility. Unavailable Windows settings cannot suppress other discovery sources.

[Executable case 7](../tests/scenarios/103-windows-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 103 -CaseNumber 7
```
