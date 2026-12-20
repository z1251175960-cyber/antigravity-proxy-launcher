# v0.8.10 release verification

Date: 2026-12-20

## Scope

This release closes the second series and the next 20-increment downstream
maintenance round. The round consists of `v0.7.1`–`v0.7.10` and
`v0.8.1`–`v0.8.10`, with `.0` tags recording each series baseline.

- Upstream: `gdSHAY/antigravity-proxy-launcher`
- Upstream baseline: `2e91fe4af33b40e42eb12eec076d91963779f20b`
- Fork: `z1251175960-cyber/antigravity-proxy-launcher`
- Final version: `v0.8.10`

The round improves bounded metadata handling, Chromium bypass normalization,
safe configuration and shortcut diagnostics, proxy discovery reports and
stable error codes, deterministic candidate/probe behavior, workflow and
manifest policy checks, repository health reporting, legacy configuration
compatibility, and release metadata validation.

## Verification commands

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim()
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-ReleaseMetadata.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim() -RequireTag -AsJson
```

The final release gate requires a clean worktree and an annotated tag resolving
to `HEAD`. The SHA-256 manifest is generated outside source control or under
an ignored output directory.

## Boundary

The release verifies local PowerShell 5.1/7 parsing and behavior, safe proxy
discovery/protocol checks, configuration compatibility, shortcut boundaries,
workflow structure, and reproducible release metadata. It does not establish
Antigravity account/OAuth/model availability or guarantee an external proxy
provider.
