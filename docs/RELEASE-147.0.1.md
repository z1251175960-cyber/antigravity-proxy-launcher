# Release v147.0.1

## Validate the manifest root and share the bounded version reader

**Change:** Resolve literal brackets and trim a normal CRLF version terminator.

Manifest generation and runtime code now agree on the source version. Invalid versions are rejected without echoing private contents. The root must be an existing regular directory, including when its name contains wildcard characters.

[Executable case 1](../tests/scenarios/147-manifest-root.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 147 -CaseNumber 1
```
