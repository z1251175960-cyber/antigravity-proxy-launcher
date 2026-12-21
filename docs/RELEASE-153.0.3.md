# Release v153.0.3

## Compare resolved configuration settings without returning their values

**Regression:** Normalize equivalent IPv6 endpoint spellings and DNS target case.

Comparison resolves defaults and normalizes proxy identities and targets. It preserves case and argument boundaries for strings and arrays. Fields explicitly setting a default are listed separately from actual setting changes. This is not a comparison of runtime connectivity.

[Executable case 3](../tests/scenarios/153-profile-diff.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 153 -CaseNumber 3
```
