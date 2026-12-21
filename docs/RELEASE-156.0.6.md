# Release v156.0.6

## Allow automation to fail on invalid settings, warnings or setting drift

**Regression:** Use exit four only for a valid comparison with changed settings.

With `-ConfigOnly`, add `-FailOn Invalid`, `-FailOn Warning` (one profile), or `-FailOn Change` (comparison). After the report is emitted, the exit code is 0 for a pass, 2 for an invalid input, 3 for warnings or 4 for differences. Without this option inspect the report as before.

[Executable case 6](../tests/scenarios/156-config-exit.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 156 -CaseNumber 6
```
