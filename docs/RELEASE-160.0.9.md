# Release v160.0.9

## Select which existing NO_PROXY rules to inherit

**Regression:** Keep invalid explicit rules invalid even with all inheritance disabled.

The default All preserves previous behavior. Process and Windows use one inherited source; None disables both. Loopback protection and explicit AdditionalNoProxy rules remain in every mode. This setting is not a Chromium bypass list or a proxy discovery filter.

[Executable case 9](../tests/scenarios/160-bypass-sources.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 160 -CaseNumber 9
```
