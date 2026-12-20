# v0.6.11 release verification

Date: 2026-12-20

## Hotfix scope

`v0.6.10` exposed a CI-only compatibility issue: on a clean Windows runner,
the Internet Settings registry object may not contain the optional
`ProxyOverride` property. Because the shared script uses strict mode, direct
property access raised an error before the launcher could build its child
process environment.

This hotfix checks for the optional property explicitly and treats it as an
empty bypass list when absent. It does not change persistent proxy settings,
registry values, credentials, or the proxy discovery policy.

## Verification

The following checks must pass before this tag is published:

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim()
```

The regression suite now calls `Get-WindowsProxyBypassValue` directly, so a
missing optional registry property cannot silently regress. The clean tagged
gate additionally uses `-RequireCleanTree -VerifyTag`.

## Evidence boundary

The failed `v0.6.10` GitHub Actions run is retained as the reason for this
hotfix. The fix addresses the observed property error; it does not claim
Antigravity account, OAuth, upstream model, or provider availability.
