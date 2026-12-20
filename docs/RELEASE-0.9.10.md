# v0.9.10 verification record

The v0.9 transport-and-diagnostics series was completed on 2026-12-20 after
refreshing `upstream/main`. No upstream commit was pending at the review point;
the downstream changes remain on the personal fork.

## Included changes

- HTTPS proxy validation performs a TLS handshake before CONNECT.
- Timeout validation is shared by all proxy discovery and protocol paths.
- Discovery reports include canonical identity, transport details, validation
  reason, and bounded elapsed timing.
- Status and configuration metadata preserve normalized probe targets and a
  redacted effective policy summary.
- Empty listener snapshots are safe, and TLS/timeout failures have stable
  protocol codes.

## Required verification

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Workflow.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-ReleaseMetadata.ps1 -ExpectedVersion 0.9.10 -RequireTag -AsJson
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 -ExpectedVersion 0.9.10 -RequireCleanTree -VerifyTag
```

These checks validate the launcher and repository artifacts only; they do not
claim that an Antigravity account, OAuth session, model, or external provider
is available.
