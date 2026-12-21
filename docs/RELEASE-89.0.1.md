# Release v89.0.1

## Validate proxy DNS labels before constructing a URI

**Change:** Require a label before the root dot.

ASCII names may use dots, letters, digits and internal hyphens. Use the ASCII IDNA form for international hostnames. These tests inspect names only and never resolve them.

[Executable case 1](../tests/scenarios/089-dns-labels.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 89 -CaseNumber 1
```
