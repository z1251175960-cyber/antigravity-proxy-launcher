# Release v105.0.4

## Fix one malformed TCP record discarding an entire listener snapshot

**Regression:** Normalize IPv4-mapped loopback and wildcard addresses consistently.

Validate Windows and fallback records independently. Only local or wildcard addresses with usable decimal ports and owner IDs are eligible. Owner and protocol checks remain mandatory for automatic selection.

[Executable case 4](../tests/scenarios/105-listener-input.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 105 -CaseNumber 4
```
