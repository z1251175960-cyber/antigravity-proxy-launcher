# Release v113.0.3

## Fix HTTP CONNECT response classification and status-line parsing

**Regression:** Allow compatibility tabs without accepting status text as a number.

See [RFC 9110 section 9.3.6](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.3.6) for the CONNECT success class and [RFC 9112 section 4](https://www.rfc-editor.org/rfc/rfc9112.html#section-4) for HTTP/1.x status lines. Reason phrases are not returned.

[Executable case 3](../tests/scenarios/113-http-status.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 113 -CaseNumber 3
```
