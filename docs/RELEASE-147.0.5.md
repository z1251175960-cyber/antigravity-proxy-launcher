# Release v147.0.5

## Validate the manifest root and share the bounded version reader

**Regression:** Do not mistake a directory for version text.

Manifest generation and runtime code now agree on the source version. Invalid versions are rejected without echoing private contents. The root must be an existing regular directory, including when its name contains wildcard characters.

[Executable case 5](../tests/scenarios/147-manifest-root.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 147 -CaseNumber 5
```
