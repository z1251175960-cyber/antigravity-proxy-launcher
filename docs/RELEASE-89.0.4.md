# Release v89.0.4

## Validate proxy DNS labels before constructing a URI

**Regression:** Enforce the 63-character per-label boundary.

ASCII names may use dots, letters, digits and internal hyphens. Use the ASCII IDNA form for international hostnames. These tests inspect names only and never resolve them.

[Executable case 4](../tests/scenarios/089-dns-labels.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 89 -CaseNumber 4
```
