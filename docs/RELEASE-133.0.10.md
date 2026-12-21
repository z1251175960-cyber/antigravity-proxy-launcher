# Release v133.0.10

## Fix missing installation roots and validate registered application paths

**Regression:** Keep explicit executable resolution independent of automatic search failures.

Auto lookup checks known per-user and machine install locations, then validated local App Paths values. It never executes registry text. An explicit AppPath still takes priority over automatic discovery.

[Executable case 10](../tests/scenarios/133-app-discovery.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 133 -CaseNumber 10
```
