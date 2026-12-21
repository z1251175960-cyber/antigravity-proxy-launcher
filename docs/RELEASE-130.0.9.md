# Release v130.0.9

## Provide a shareable diagnostic summary without machine or endpoint identifiers

**Regression:** Keep the machine-readable full report available when sharing is not selected.

diagnose.ps1 -Shareable returns a separate JSON summary. It omits proxy and destination addresses, process records, URLs, environment presence and free-text details. Network tests still follow the requested route.

[Executable case 9](../tests/scenarios/130-shareable-diagnostic.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 130 -CaseNumber 9
```
