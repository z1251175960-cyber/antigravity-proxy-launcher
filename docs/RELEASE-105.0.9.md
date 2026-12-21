# Release v105.0.9

## Fix one malformed TCP record discarding an entire listener snapshot

**Regression:** Avoid looking up an unrelated port when candidates share an address.

Validate Windows and fallback records independently. Only local or wildcard addresses with usable decimal ports and owner IDs are eligible. Owner and protocol checks remain mandatory for automatic selection.

[Executable case 9](../tests/scenarios/105-listener-input.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 105 -CaseNumber 9
```
