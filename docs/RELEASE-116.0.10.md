# Release v116.0.10

## Validate response field boundaries without logging proxy headers

**Regression:** Classify invalid fields separately from a truncated reply on a live fixture.

A malformed field is distinct from a complete HTTP refusal. The launcher treats response headers as untrusted input and never returns their values. [HTTP/1.1 fields](https://www.rfc-editor.org/rfc/rfc9112.html#section-5).

[Executable case 10](../tests/scenarios/116-http-fields.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 116 -CaseNumber 10
```
