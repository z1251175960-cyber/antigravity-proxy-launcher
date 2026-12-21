# Release v130.0.6

## Provide a shareable diagnostic summary without machine or endpoint identifiers

**Regression:** Carry zero or one diagnostic result as an array after JSON serialization.

diagnose.ps1 -Shareable returns a separate JSON summary. It omits proxy and destination addresses, process records, URLs, environment presence and free-text details. Network tests still follow the requested route.

[Executable case 6](../tests/scenarios/130-shareable-diagnostic.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 130 -CaseNumber 6
```
