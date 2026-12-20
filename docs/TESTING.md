# Testing and release verification

The project is intentionally dependency-light and can be checked with the Windows-inbox Windows PowerShell 5.1 or with PowerShell 7.

## Regression suite

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
```

The suite checks PowerShell parsing, offline configuration and URL validation, Windows argument quoting, process-only environment inheritance, local HTTP CONNECT/SOCKS5 fixtures, HTTPS/TLS negative transport behavior, manifest boundaries, and live proxy discovery when a supported proxy is present. Live checks are informational when no proxy is available.

## Release gate

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Release.ps1 -ExpectedVersion (Get-Content .\VERSION).Trim() -RunBothPowerShell
```

The gate runs the regression suite, `git diff --check`, semantic version checks, cross-PowerShell JSON contract validation, and repository-relative SHA-256 manifest validation. The default manifest is deterministic; use `-IncludeGeneratedAtUtc` only for a human-timestamped export. Use `-ManifestPath` only for an output path outside the repository or an intentionally ignored export directory.

For a local cross-version release check, add `-RunBothPowerShell`; it requires
both `powershell.exe` (Windows PowerShell 5.1) and `pwsh.exe` (PowerShell 7),
records the tested host paths, and reports `jsonContract: passed` in the gate
result.

The release gate also checks that `VERSION`, `CHANGELOG.md`, and the matching
`docs/RELEASE-X.Y.Z.md` heading agree. Run the documentation-only check with:

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Documentation.ps1 -ExpectedVersion (Get-Content .\VERSION).Trim()
```
