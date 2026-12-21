# Release v130.0.2

## Provide a shareable diagnostic summary without machine or endpoint identifiers

**Regression:** Retain human-actionable failure codes rather than free-text details.

diagnose.ps1 -Shareable returns a separate JSON summary. It omits proxy and destination addresses, process records, URLs, environment presence and free-text details. Network tests still follow the requested route.

[Executable case 2](../tests/scenarios/130-shareable-diagnostic.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 130 -CaseNumber 2
```
