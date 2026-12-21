# Release v153.0.9

## Compare resolved configuration settings without returning their values

**Regression:** Report a malformed base before attempting to compare two invalid files.

Comparison resolves defaults and normalizes proxy identities and targets. It preserves case and argument boundaries for strings and arrays. Fields explicitly setting a default are listed separately from actual setting changes. This is not a comparison of runtime connectivity.

[Executable case 9](../tests/scenarios/153-profile-diff.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 153 -CaseNumber 9
```
