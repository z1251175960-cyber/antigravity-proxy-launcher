# Release v177.0.5

## Require version-matched test counts from each release-gate host

**Regression:** Reject an earlier version report that happens to have the expected counts.

The release gate now compares the parsed scenario index with a compact record from the actual test process. A missing, duplicate or mismatched report fails the gate. No pass state is inferred from a localized help string or the process exit code alone.

[Executable case 5](../tests/scenarios/177-scenario-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 177 -CaseNumber 5
```
