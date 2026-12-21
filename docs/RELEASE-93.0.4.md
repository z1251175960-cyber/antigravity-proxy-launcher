# Release v93.0.4

## Inspect a profile without discovery, process queries or network traffic

**Regression:** Enforce the file remote policy without doing a DNS lookup.

Get-AntigravityProxyStatus.ps1 -ConfigOnly reports valid for the file policy only. It never reports proxy or app health. Use -NoConfig to inspect the defaults.

[Executable case 4](../tests/scenarios/093-offline-check.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 93 -CaseNumber 4
```
