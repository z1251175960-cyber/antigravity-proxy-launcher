# Release v164.0.3

## Apply the same owner-path requirement in profiles and runtime checks

**Regression:** Recognize an unused remote permission without weakening automatic owner checks.

RequireOwnerPath is a JSON boolean. When enabled, the launcher requires matching process-path evidence for local listeners. An explicit proxy with AllowRemoteProxy requests protocol-only validation and conflicts with an owner requirement. Auto always checks listeners; this is not publisher signature verification.

[Executable case 3](../tests/scenarios/164-profile-owner.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 164 -CaseNumber 3
```
