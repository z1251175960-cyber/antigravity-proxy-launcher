# v0.7.10 release verification

Date: 2026-12-20

## Scope

This release closes the first series of the next downstream maintenance round.
It covers `v0.7.1`–`v0.7.10` and keeps the upstream/fork boundary unchanged.

- Upstream: `gdSHAY/antigravity-proxy-launcher`
- Upstream baseline: `2e91fe4af33b40e42eb12eec076d91963779f20b`
- Fork: `z1251175960-cyber/antigravity-proxy-launcher`
- Series: `v0.7`

The series adds bounded semantic-version reads, deterministic oversized-file
handling, Chromium bypass normalization, safe configuration metadata, stable
proxy endpoint display, detailed discovery reports, opt-in status discovery
diagnostics, stable launcher error codes, and offline structured-failure tests.

## Verification commands

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim()
```

The final tagged checkout additionally uses `-RequireCleanTree -VerifyTag`.
Generated manifests should be exported outside the repository or into an
ignored output directory.

## Boundary

The tests validate launcher parsing, local proxy discovery, protocol
handshakes, configuration and bypass normalization, diagnostics, per-process
environment injection, and release reproducibility. They do not establish
Antigravity account/OAuth/model availability or guarantee any external proxy
provider.
