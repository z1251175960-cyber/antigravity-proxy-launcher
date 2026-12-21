# Release v177.0.4

## Require version-matched test counts from each release-gate host

**Regression:** Reject an evidence line containing malformed JSON without echoing its contents.

The release gate now compares the parsed scenario index with a compact record from the actual test process. A missing, duplicate or mismatched report fails the gate. No pass state is inferred from a localized help string or the process exit code alone.

[Executable case 4](../tests/scenarios/177-scenario-evidence.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 177 -CaseNumber 4
```
