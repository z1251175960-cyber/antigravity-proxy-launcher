# Release v97.0.6

## Explain how to correct invalid profiles

**Change:** Identify the supported schema without copying a submitted value.

The configuration report includes a short next step for known issues. Use errorContext for automation. Guidance is human-readable and never interpolates profile values.

[Executable case 6](../tests/scenarios/097-configuration-guidance.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 97 -CaseNumber 6
```
