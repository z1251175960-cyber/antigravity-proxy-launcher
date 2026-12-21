# Release v104.0.2

## Read unambiguous Clash listener definitions across line-ending formats

**Regression:** Support CR-only runtime files without treating a comment as the next line.

Discovery reads only the supported top-level scalar listener keys in the known runtime files. An unreadable or ambiguous source does not prevent checking other sources. This is not a general YAML parser.

[Executable case 2](../tests/scenarios/104-clash-settings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 104 -CaseNumber 2
```
