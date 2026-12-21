# Release v99.0.2

## Report broad NO_PROXY settings without listing private domains

**Regression:** Detect a literal inherited wildcard as a broad bypass indication.

Status shows the number of distinct inherited and Windows entries before merging. The effective count also includes loopback defaults. A literal wildcard can affect tools that honor NO_PROXY, but does not prove a request bypassed its proxy.

[Executable case 2](../tests/scenarios/099-bypass-summary.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 99 -CaseNumber 2
```
