# Release v148.0.6

## Cover hidden source files and bind hashes to the measured stream

**Regression:** Filter numbered backup files and legacy test launchers without treating infixes as extensions.

Manifests now include hidden source files, skip local settings, dot-env files, shortcuts, backups, Git metadata and generated output, and fail on unreadable entries. Always export from a clean tree: exclusions are not a general privacy filter.

[Executable case 6](../tests/scenarios/148-manifest-inventory.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 148 -CaseNumber 6
```
