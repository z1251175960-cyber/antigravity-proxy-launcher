# Release v113.0.8

## Fix HTTP CONNECT response classification and status-line parsing

**Change:** Treat successful non-200 CONNECT replies as tunnel acknowledgements.

See [RFC 9110 section 9.3.6](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.3.6) for the CONNECT success class and [RFC 9112 section 4](https://www.rfc-editor.org/rfc/rfc9112.html#section-4) for HTTP/1.x status lines. Reason phrases are not returned.

[Executable case 8](../tests/scenarios/113-http-status.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 113 -CaseNumber 8
```
