# Release v159.0.8

## Detect oversized merged NO_PROXY values without truncating bypass rules

**Regression:** Require a complete value or fail with a stable environment error code.

The launcher caps the final NO_PROXY value at 32,766 UTF-16 units. Runtime status reports the merged size and an explicit fits flag; that is separate from a successful proxy handshake. Process preparation fails instead of silently dropping exclusions.

[Executable case 8](../tests/scenarios/159-no-proxy-budget.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 159 -CaseNumber 8
```
