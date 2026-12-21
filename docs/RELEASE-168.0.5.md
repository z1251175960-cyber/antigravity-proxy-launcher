# Release v168.0.5

## Encode an explicit profile in a canonical shortcut command

**Regression:** Reject relative paths, alternate streams and paths containing traversal components.

The original auto shortcut still forces Auto. A profile shortcut instead passes a literal absolute JSON path and lets that profile select its proxy. Recognition requires a full round trip with the expected launcher and target; no profile is loaded while inspecting ownership.

[Executable case 5](../tests/scenarios/168-profile-shortcut.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 168 -CaseNumber 5
```
