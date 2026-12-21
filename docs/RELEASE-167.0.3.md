# Release v167.0.3

## Provide an editor schema and a complete copyable profile

**Regression:** Match each documented default with the corresponding runtime type and value.

The full source contains launcher.schema.json for editor association; launcher.example.json shows every non-null default. The schema is a structural guide using canonical spellings. Offline ConfigOnly remains authoritative for syntax, policy and Windows-specific constraints.

[Executable case 3](../tests/scenarios/167-profile-schema.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 167 -CaseNumber 3
```
