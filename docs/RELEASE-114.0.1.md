# Release v114.0.1

## Fix truncated CONNECT replies being accepted after only a status line

**Fix:** Treat EOF after a success line as incomplete rather than a tunnel.

A successful HTTP tunnel probe must see a complete CRLF-delimited header section. Status and total sizes are bounded and the existing timeout is shared across all fragments. No response header values are returned.

[Executable case 1](../tests/scenarios/114-http-head.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 114 -CaseNumber 1
```
