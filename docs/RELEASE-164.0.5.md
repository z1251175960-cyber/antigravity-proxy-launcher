# Release v164.0.5

## Apply the same owner-path requirement in profiles and runtime checks

**Regression:** Preserve file owner requirements in the offline plan unless explicitly overridden.

RequireOwnerPath is a JSON boolean. When enabled, the launcher requires matching process-path evidence for local listeners. An explicit proxy with AllowRemoteProxy requests protocol-only validation and conflicts with an owner requirement. Auto always checks listeners; this is not publisher signature verification.

[Executable case 5](../tests/scenarios/164-profile-owner.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 164 -CaseNumber 5
```
