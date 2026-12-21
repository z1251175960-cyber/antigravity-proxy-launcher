# Release v114.0.2

## Fix truncated CONNECT replies being accepted after only a status line

**Regression:** Distinguish an empty transport reply from partial header bytes.

A successful HTTP tunnel probe must see a complete CRLF-delimited header section. Status and total sizes are bounded and the existing timeout is shared across all fragments. No response header values are returned.

[Executable case 2](../tests/scenarios/114-http-head.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 114 -CaseNumber 2
```
