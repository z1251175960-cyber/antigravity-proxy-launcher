# Release v111.0.1

## Offer stricter local selection that requires matching process paths

**Change:** Stop before probing a name-only listener when a path is required.

With -RequireOwnerPath, a recognized name without a readable matching executable path cannot qualify. This is a filename check, not a trust or signature assertion. Protocol checks still run for qualifying listeners.

[Executable case 1](../tests/scenarios/111-owner-path-policy.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 111 -CaseNumber 1
```
