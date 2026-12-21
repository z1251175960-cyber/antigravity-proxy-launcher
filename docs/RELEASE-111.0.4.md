# Release v111.0.4

## Offer stricter local selection that requires matching process paths

**Regression:** Keep owner mismatches distinct from an unavailable path.

With -RequireOwnerPath, a recognized name without a readable matching executable path cannot qualify. This is a filename check, not a trust or signature assertion. Protocol checks still run for qualifying listeners.

[Executable case 4](../tests/scenarios/111-owner-path-policy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 111 -CaseNumber 4
```
