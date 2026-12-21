# Release v89.0.3

## Validate proxy DNS labels before constructing a URI

**Regression:** Disallow edge hyphens on the first or a later label.

ASCII names may use dots, letters, digits and internal hyphens. Use the ASCII IDNA form for international hostnames. These tests inspect names only and never resolve them.

[Executable case 3](../tests/scenarios/089-dns-labels.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 89 -CaseNumber 3
```
