# Release v97.0.7

## Explain how to correct invalid profiles

**Change:** Guide callers toward a single argv representation.

The configuration report includes a short next step for known issues. Use errorContext for automation. Guidance is human-readable and never interpolates profile values.

[Executable case 7](../tests/scenarios/097-configuration-guidance.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 97 -CaseNumber 7
```
