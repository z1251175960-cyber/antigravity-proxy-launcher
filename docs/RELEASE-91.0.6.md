# Release v91.0.6

## Fix invisible control characters in Chromium bypass settings

**Regression:** Leave Chromium local-name and wildcard expressions intact.

Lists retain meaningful wildcard, local-name and host/port entries. These tests verify the launch argument value, not a change to Windows settings. Nonprinting controls are rejected rather than forwarded to the new process.

[Executable case 6](../tests/scenarios/091-bypass-input.ps1) · [Test guide](TESTING.md)

```powershell
.\tests\Test-Scenarios.ps1 -Series 91 -CaseNumber 6
```
