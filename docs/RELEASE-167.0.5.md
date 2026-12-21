# Release v167.0.5

## Provide an editor schema and a complete copyable profile

**Regression:** Match timeout and discovery boundary documentation with the loader.

The full source contains launcher.schema.json for editor association; launcher.example.json shows every non-null default. The schema is a structural guide using canonical spellings. Offline ConfigOnly remains authoritative for syntax, policy and Windows-specific constraints.

[Executable case 5](../tests/scenarios/167-profile-schema.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 167 -CaseNumber 5
```
