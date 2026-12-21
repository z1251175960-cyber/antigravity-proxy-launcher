# Release v115.0.3

## Process provisional HTTP responses before a final CONNECT reply

**Regression:** Allow different informational codes without assuming a successful final result.

Read informational responses under one cumulative byte and time budget. The launcher allows up to eight provisional responses. A protocol switch does not acknowledge a CONNECT tunnel. See [RFC 9110 section 15.2](https://www.rfc-editor.org/rfc/rfc9110.html#section-15.2).

[Executable case 3](../tests/scenarios/115-http-interim.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 115 -CaseNumber 3
```
