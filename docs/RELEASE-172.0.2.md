# Release v172.0.2

## Use the same explicit proxy profile in connectivity diagnostics

**Regression:** Use configured probe settings without inheriting application argument contents.

Run `diagnose.ps1 -ConfigPath profile.json -Shareable`. An explicit profile defaults to Proxy only. Select Both explicitly for a direct comparison. Direct-only and profile input are mutually exclusive. Without ConfigPath diagnostics keep their original behavior and never auto-load a local profile.

[Executable case 2](../tests/scenarios/172-diagnostic-profile.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 172 -CaseNumber 2
```
