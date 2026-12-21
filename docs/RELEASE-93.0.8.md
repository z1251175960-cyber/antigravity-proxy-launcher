# Release v93.0.8

## Inspect a profile without discovery, process queries or network traffic

**Regression:** Make runtime-only overrides explicit errors in file inspection mode.

Get-AntigravityProxyStatus.ps1 -ConfigOnly reports valid for the file policy only. It never reports proxy or app health. Use -NoConfig to inspect the defaults.

[Executable case 8](../tests/scenarios/093-offline-check.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 93 -CaseNumber 8
```
