# Release v113.0.10

## Fix HTTP CONNECT response classification and status-line parsing

**Regression:** Never follow redirects or report a 3xx tunnel as connected.

See [RFC 9110 section 9.3.6](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.3.6) for the CONNECT success class and [RFC 9112 section 4](https://www.rfc-editor.org/rfc/rfc9112.html#section-4) for HTTP/1.x status lines. Reason phrases are not returned.

[Executable case 10](../tests/scenarios/113-http-status.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 113 -CaseNumber 10
```
