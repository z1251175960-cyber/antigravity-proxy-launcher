# Release v133.0.8

## Fix missing installation roots and validate registered application paths

**Regression:** Skip nonexistent earlier files while keeping literal names in a later install.

Auto lookup checks known per-user and machine install locations, then validated local App Paths values. It never executes registry text. An explicit AppPath still takes priority over automatic discovery.

[Executable case 8](../tests/scenarios/133-app-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 133 -CaseNumber 8
```
