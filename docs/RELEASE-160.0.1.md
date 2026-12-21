# Release v160.0.1

## Select which existing NO_PROXY rules to inherit

**Change:** Preserve existing behavior when the source is not specified.

The default All preserves previous behavior. Process and Windows use one inherited source; None disables both. Loopback protection and explicit AdditionalNoProxy rules remain in every mode. This setting is not a Chromium bypass list or a proxy discovery filter.

[Executable case 1](../tests/scenarios/160-bypass-sources.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 160 -CaseNumber 1
```
