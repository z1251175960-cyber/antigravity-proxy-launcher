# Release v104.0.8

## Read unambiguous Clash listener definitions across line-ending formats

**Regression:** Respect an explicit end marker and allow comments before a document header.

Discovery reads only the supported top-level scalar listener keys in the known runtime files. An unreadable or ambiguous source does not prevent checking other sources. This is not a general YAML parser.

[Executable case 8](../tests/scenarios/104-clash-settings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 104 -CaseNumber 8
```
