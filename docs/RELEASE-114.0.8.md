# Release v114.0.8

## Fix truncated CONNECT replies being accepted after only a status line

**Regression:** Find a field terminator when CR and LF straddle a read boundary.

A successful HTTP tunnel probe must see a complete CRLF-delimited header section. Status and total sizes are bounded and the existing timeout is shared across all fragments. No response header values are returned.

[Executable case 8](../tests/scenarios/114-http-head.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 114 -CaseNumber 8
```
