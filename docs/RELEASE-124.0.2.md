# Release v124.0.2

## Fix skipped diagnostic routes being counted as failed network requests

**Regression:** Do not blame an unavailable proxy for a failed direct request.

The new routeVerdict uses all combinations of reachable, failed and skipped. Existing two-route verdict values remain available for consumers. An HTTP error response can still be transport evidence.

[Executable case 2](../tests/scenarios/124-route-verdict.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 124 -CaseNumber 2
```
