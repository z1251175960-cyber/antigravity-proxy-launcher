# Release v89.0.9

## Validate proxy DNS labels before constructing a URI

**Regression:** Allow a single enterprise DNS label with an internal hyphen.

ASCII names may use dots, letters, digits and internal hyphens. Use the ASCII IDNA form for international hostnames. These tests inspect names only and never resolve them.

[Executable case 9](../tests/scenarios/089-dns-labels.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 89 -CaseNumber 9
```
