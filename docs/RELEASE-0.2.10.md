# 0.2.10 release checklist

This release closes the ten-version local enhancement series from `0.2.1` through `0.2.10`.

## Scope

- Dynamic local proxy discovery and active HTTP/SOCKS5 validation.
- Per-process environment injection and Chromium proxy flags.
- Strict local configuration, executable discovery, IPv6 loopback support, and redacted JSON diagnostics.
- Windows PowerShell tests and GitHub Actions regression workflow.
- SHA-256 release manifest generation with `scripts/New-ReleaseManifest.ps1`.

## Verification command

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\New-ReleaseManifest.ps1 -OutputPath .\release-manifest.json
```

`release-manifest.json` is a generated local artifact and should only be committed when a release-specific snapshot is intended.
