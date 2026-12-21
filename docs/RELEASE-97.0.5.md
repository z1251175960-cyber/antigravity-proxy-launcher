# Release v97.0.5

## Explain how to correct invalid profiles

**Change:** Explain the difference between unknown keys and duplicate keys.

The configuration report includes a short next step for known issues. Use errorContext for automation. Guidance is human-readable and never interpolates profile values.

[Executable case 5](../tests/scenarios/097-configuration-guidance.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 97 -CaseNumber 5
```
