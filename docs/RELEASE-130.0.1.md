# Release v130.0.1

## Provide a shareable diagnostic summary without machine or endpoint identifiers

**Change:** Exclude endpoint details, system metadata and unknown fields by construction.

diagnose.ps1 -Shareable returns a separate JSON summary. It omits proxy and destination addresses, process records, URLs, environment presence and free-text details. Network tests still follow the requested route.

[Executable case 1](../tests/scenarios/130-shareable-diagnostic.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 130 -CaseNumber 1
```
