# Release v105.0.7

## Fix one malformed TCP record discarding an entire listener snapshot

**Change:** Refuse a netstat record assembled from multiple output lines.

Validate Windows and fallback records independently. Only local or wildcard addresses with usable decimal ports and owner IDs are eligible. Owner and protocol checks remain mandatory for automatic selection.

[Executable case 7](../tests/scenarios/105-listener-input.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 105 -CaseNumber 7
```
