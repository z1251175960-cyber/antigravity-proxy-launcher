# Release v114.0.5

## Fix truncated CONNECT replies being accepted after only a status line

**Regression:** Accept a complete head using the exact permitted number of bytes.

A successful HTTP tunnel probe must see a complete CRLF-delimited header section. Status and total sizes are bounded and the existing timeout is shared across all fragments. No response header values are returned.

[Executable case 5](../tests/scenarios/114-http-head.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 114 -CaseNumber 5
```
