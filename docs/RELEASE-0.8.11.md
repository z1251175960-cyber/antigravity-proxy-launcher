# v0.8.11 release verification

Date: 2026-12-20

## Hotfix scope

`v0.8.10` exposed a CI-only assumption in `Get-RepositoryHealth.ps1`:
GitHub Actions checkout does not create the local `upstream/main` ref that is
available in the developer clone. Under strict PowerShell error handling, the
missing optional ref caused the health summary test to fail.

The hotfix treats an unavailable optional Git ref as an empty field while
retaining the local `HEAD`, branch, origin, clean-tree, tracked-file, and tag
metadata. It does not fetch, modify remotes, or weaken release checks.

## Verification

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion (Get-Content .\VERSION).Trim()
```

The final tagged gate uses `-RequireCleanTree -VerifyTag` and
`Test-ReleaseMetadata.ps1 -RequireTag`.

## Evidence boundary

The failed `v0.8.10` Actions runs are retained as diagnosis evidence. This
hotfix addresses the observed missing-ref error; it does not claim
Antigravity account, OAuth, model, or external-provider availability.
