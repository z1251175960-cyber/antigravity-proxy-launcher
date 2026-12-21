# Release v159.0.10

## Detect oversized merged NO_PROXY values without truncating bypass rules

**Regression:** Apply the cap after deduplication rather than to the sum of registry fragments.

The launcher caps the final NO_PROXY value at 32,766 UTF-16 units. Runtime status reports the merged size and an explicit fits flag; that is separate from a successful proxy handshake. Process preparation fails instead of silently dropping exclusions.

[Executable case 10](../tests/scenarios/159-no-proxy-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 159 -CaseNumber 10
```
