# v0.4.10 release checklist

This release closes the second ten-version enhancement series (`v0.4.0` through `v0.4.10`) and the complete 20-version maintenance request (`v0.3.0` through `v0.4.10`).

## Included improvements

- Versioned local configuration with bounded proxy validation timeout and Chromium bypass policy.
- Local and explicitly allowed remote proxy protocol validation.
- Active listener discovery, `netstat.exe` fallback, owner diagnostics, and registry/App Paths executable discovery.
- Structured JSON status, validation/launch output, and safe JSON argument-list invocation.
- Deterministic HTTP CONNECT/SOCKS5 regression fixtures and release-gate validation.
- Windows PowerShell 5.1/7 CI matrix and non-overwriting shortcut backups.

## Verification

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 -ExpectedVersion 0.4.10
```

The final SHA-256 manifest is generated outside the repository at delivery time. It excludes local configuration and output artifacts and contains repository-relative paths only.
