# Release v124.0.7

## Fix skipped diagnostic routes being counted as failed network requests

**Regression:** Call both routes failed only when both were actually attempted.

The new routeVerdict uses all combinations of reachable, failed and skipped. Existing two-route verdict values remain available for consumers. An HTTP error response can still be transport evidence.

[Executable case 7](../tests/scenarios/124-route-verdict.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 124 -CaseNumber 7
```
