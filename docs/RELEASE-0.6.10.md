# v0.6.10 release verification

Date: 2026-12-20

## Scope

This release closes the downstream `v0.5`/`v0.6` maintenance round, covering
20 numbered incremental releases (`v0.5.1` through `v0.5.10` and `v0.6.1`
through `v0.6.10`). It is
published from the personal fork and does not modify the original upstream
repository.

- Upstream repository: `gdSHAY/antigravity-proxy-launcher`
- Upstream branch: `main`
- Upstream baseline: `2e91fe4af33b40e42eb12eec076d91963779f20b`
- Fork repository: `z1251175960-cyber/antigravity-proxy-launcher`
- Release tag: `v0.6.10`

The final upstream fetch on 2026-12-20 found no commits after the recorded
baseline. All changes in this round remain downstream changes on the fork.

## Verification commands

Run these from the repository root on Windows:

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim()
```

For a clean tagged checkout, add `-RequireCleanTree -VerifyTag` to the release
gate. To export a reproducible manifest without adding it to the repository,
pass `-ManifestPath` to an ignored or external path.

## Verification result

The local pre-release run completed successfully in both available Windows
PowerShell 5.1 and PowerShell 7. The workflow structure check and release gate
also passed. The live proxy check used the locally available Clash listener
when present; if no supported local proxy exists, that part remains
informational and the offline tests still determine the release result.

The release manifest contains repository-relative SHA-256 entries and excludes
`.git`, `output`, `launcher.local.json`, generated release manifests, and backup
files. No proxy credentials, OAuth data, or local configuration are part of the
release.

## Boundary

This release verifies launcher parsing, discovery, protocol handshakes,
configuration validation, per-process environment injection, shortcut safety,
workflow structure, and release reproducibility. It does not claim that an
Antigravity account, OAuth session, upstream model endpoint, or a particular
proxy provider is available.
