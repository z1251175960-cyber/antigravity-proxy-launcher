# Release v104.0.4

## Read unambiguous Clash listener definitions across line-ending formats

**Regression:** Read quoted decimal values followed by a separated YAML comment.

Discovery reads only the supported top-level scalar listener keys in the known runtime files. An unreadable or ambiguous source does not prevent checking other sources. This is not a general YAML parser.

[Executable case 4](../tests/scenarios/104-clash-settings.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 104 -CaseNumber 4
```
