# Release v154.0.3

## Add offline profile comparison to the status command

**Regression:** Keep the compact summary free of input paths and show changed field names.

Use `-ConfigOnly -ConfigPath old.json -CompareConfigPath new.json -AsJson` or add `-NoConfig` instead of the first path to compare with built-in defaults. No proxy discovery or application lookup runs. The comparison distinguishes invalid inputs from an unchanged profile.

[Executable case 3](../tests/scenarios/154-compare-cli.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 154 -CaseNumber 3
```
