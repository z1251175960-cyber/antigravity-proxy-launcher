# Release v145.0.9

## Verify a Windows ZIP against a trusted source copy

**Regression:** Reject a genuine ZIP containing an unexpected file even with a matching container pin.

Use `.\scripts\Test-LauncherPackage.ps1 -Path .\windows.zip -ExpectedSha256 <hex> -AsJson` in the matching full source tree. It checks both the optional container pin and the 12 required source files. A digest is not proof of publisher identity; use a trusted checkout with matching line endings.

[Executable case 9](../tests/scenarios/145-verify-package.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 145 -CaseNumber 9
```
