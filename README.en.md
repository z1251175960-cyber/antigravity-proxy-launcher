<div align="center">

<h1>Antigravity Proxy Launcher</h1>

<b>Launch Antigravity with a verified process-only proxy on Windows</b><br>
PowerShell discovery and an optional legacy VBS launcher. No persistent proxy changes.

[简体中文](./README.md) | **English**

<img src="https://img.shields.io/badge/platform-Windows-0078d4?style=flat-square&logo=windows&logoColor=white" alt="Windows">
<img src="https://img.shields.io/badge/for-Google%20Antigravity-4285f4?style=flat-square&logo=google&logoColor=white" alt="Antigravity">
<img src="https://img.shields.io/badge/type-Agent%20Skill-ff4d6d?style=flat-square" alt="Skill">
<img src="https://img.shields.io/badge/license-MIT-8b8b8b?style=flat-square" alt="License">

</div>

---

Behind a local proxy (Clash, v2rayN, ...), the browser sign-in succeeds, but the Antigravity client then shows:

<div align="center">
<img src="./docs/fail.png" width="880" alt="Antigravity sign-in error">
<br>
<sub><code>Post "https://oauth2.googleapis.com/token": dial tcp 74.125.195.95:443: connectex: A connection attempt failed ...</code></sub>
</div>

<br>

After launching through this project's launcher:

<div align="center">
<img src="./docs/success.jpg" width="560" alt="Authenticated successfully">
</div>

## 🔍 Root cause

| Component | Finds its proxy via | Result |
| --- | --- | --- |
| `Antigravity.exe` (Electron UI, opens the browser login) | Windows **system proxy** | ✅ login page works |
| `resources\bin\language_server.exe` (**Go** backend, exchanges the auth code for tokens) | **only** `HTTP_PROXY` / `HTTPS_PROXY` env vars (Go `net/http` `ProxyFromEnvironment`) | ❌ connects directly, times out |

`dial tcp ...: connectex` is a Go standard-library error: the login itself worked, the backend's token exchange did not.

The legacy VBS launcher sets the variables inside its own `wscript.exe` process (`WScript.Shell.Environment("PROCESS")`) and then starts `Antigravity.exe`, which - together with `language_server.exe` - inherits them. `NO_PROXY=localhost,127.0.0.1,::1` keeps local UI ↔ backend traffic direct. Nothing is written to the registry or to user/system environment variables, so git, npm, pip and everything else are untouched.

## Downstream Windows enhancements

This fork keeps the upstream VBS launcher and adds a PowerShell launcher that discovers and actively validates the current local proxy. It supports Clash/V2Ray-style runtime listener discovery, process ownership checks, HTTP CONNECT/SOCKS5 handshakes, registry App Paths executable discovery, per-process environment injection, Chromium proxy flags, strict `launcher.local.json` schema validation, structured JSON diagnostics, safe JSON argument lists, and a PowerShell 5.1/7 regression suite. Explicit `-AllowRemoteProxy` endpoints are still required to complete a protocol handshake.

Get the [portable Windows ZIP](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/releases/latest), extract it, then open PowerShell in the extracted folder. See [VERSION](VERSION) for the source version. The ZIP only includes the dynamic launcher, its runtime dependencies and a quick-start guide.

1. Check the proxy without starting Antigravity: `.\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -SkipAppCheck -AsJson`.
2. Fully close Antigravity and run `.\scripts\Start-AntigravityWithCurrentProxy.ps1`. Supply `-AppPath` with an absolute path for a nonstandard install.
3. Optional: preview the dynamic shortcut with `.\scripts\install-auto.ps1 -WhatIf`. Remove it from the original installation folder with `.\scripts\uninstall-auto.ps1`.

Auto mode checks process proxy variables, Windows proxy settings, top-level Clash ports and active listeners, in that order. The host and port must be explicit. Credentials and URL paths are not supported. An explicit `-AllowRemoteProxy` endpoint is protocol-only; it does not relax ownership checks for automatic discovery. A malformed or explicitly missing configuration prevents discovery unless `-NoConfig` is specified.

For structured argv call the script directly from PowerShell with `-ArgumentsJson`. Empty and single-item arrays remain distinct on both hosts. An explicit list overrides configured raw arguments. Settings also support `"ArgumentList": ["--name", "two words", ""]`. Omit `Arguments` or leave it empty when using a list. Explicit `-Arguments` and `-ArgumentsJson` both override the configured mode.

For machine-readable validation:

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Start-AntigravityWithCurrentProxy.ps1 -ValidateOnly -AsJson
```

See [`docs/TESTING.md`](./docs/TESTING.md) for the cross-version release gate and [`docs/GITHUB-UPSTREAM.md`](./docs/GITHUB-UPSTREAM.md) for the upstream/fork boundary.

### Offline first

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -AsJson
.\scripts\Start-AntigravityWithCurrentProxy.ps1 -PlanOnly -AsJson
.\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -ConfigOnly -CompareConfigPath .\launcher.example.json -AsJson
```

These commands validate settings, preview the resolved launch flags and compare a file against defaults. They do not probe a proxy or start the application. Unlike a plan, `-ValidateOnly` performs an actual proxy check. For automation use `-FailOn Invalid`, `-FailOn Warning` (one file) or `-FailOn Change` (comparison): exit codes are 0 for a pass, 2 for invalid input, 3 for warnings and 4 for drift. The [editor schema](launcher.schema.json) describes canonical names; use external editor associations, not a `$schema` profile field.

- `DiscoverySource` selects All, Environment, Windows, Clash or Listeners. `DiscoveryMaxCandidates` and `DiscoveryBudgetMilliseconds` limit the search. The budget controls scheduling, not cancellation of Windows API calls. `RequireOwnerPath` requires matching local process-path evidence. It cannot be combined with an explicit endpoint in protocol-only mode.
- `NoProxySource` selects All, Process, Windows or None. Loopback entries and `AdditionalNoProxy` remain in all modes. Chromium has its own bypass list.
- Add `-ConfigPath .\launcher.local.json -ShortcutName Team.lnk` to `install-auto.ps1` to pin a profile rather than override it with Auto. Preview with `-WhatIf -AsJson`. Use `uninstall-auto.ps1 -Archive` to retain the link. With the same name and folder, inspect `Get-ShortcutMetadata.ps1 -IncludeBackupDetails -AsJson`. Use `install-auto.ps1 -RestoreBackupIndex 0 -ExpectedBackupSha256 $trustedHash` only for a trusted slot. This rebuilds the recognized command, leaves the backup intact and requires an unused name. Preview does not assert ownership.
- For support use `.\scripts\Get-AntigravityProxyStatus.ps1 -Shareable -SkipAppCheck`. Full status may include local paths and process or proxy information. HTTP CONNECT requires a complete final 2xx response; SOCKS5 checks no-auth negotiation only. Neither verifies sign-in.

## Legacy fixed-port VBS installation (full source only)

```powershell
git clone https://github.com/z1251175960-cyber/antigravity-proxy-launcher.git
cd antigravity-proxy-launcher\scripts
powershell -ExecutionPolicy Bypass -File .\diagnose.ps1 -Proxy http://127.0.0.1:7890   # optional
powershell -ExecutionPolicy Bypass -File .\install.ps1  -Proxy http://127.0.0.1:7890
```

Then **fully quit Antigravity** (tray → Quit / end every `Antigravity.exe`) and start it from the new desktop shortcut. A still-running instance would swallow the new launch without the variables.

| Option | Default | Meaning |
| --- | --- | --- |
| `-Proxy` | `http://127.0.0.1:7890` | Your local HTTP proxy |
| `-AppDir` | auto-detect | Antigravity install folder |
| `-ExtraArgs` | Start Menu shortcut args | Extra args for `Antigravity.exe` |
| `-ReplaceStartMenu` | off | Also point the Start Menu shortcut at the launcher (backed up) |
| `-NoShortcut` | off | Only write the VBS |

Manual alternative: edit `Const PROXY = "..."` at the top of [`scripts/Antigravity-Proxy.vbs`](./scripts/Antigravity-Proxy.vbs) and double-click it.

As an **Agent Skill**: drop the repo into your skills folder; the agent follows [`SKILL.md`](./SKILL.md) (diagnose → install → relaunch → verify).

## Release verification

Compare `Get-FileHash -Algorithm SHA256` with trusted release digests before running scripts. The attached `*-source.zip` is the reference for `release-manifest.json`. Use the matching full source for `Test-LauncherPackage.ps1` and `Test-ReleaseManifest.ps1`; see [verification instructions](docs/TESTING.md) and [series index](docs/SERIES.md). A test-only increment adds coverage rather than a new feature.

## 🩺 Diagnose

Without a profile, `diagnose.ps1` defaults to Both and sends an unauthenticated synthetic POST directly and, if available, through the verified proxy. Use `-Route Proxy` to avoid a direct comparison. `-ConfigPath` selects a profile explicitly and defaults to Proxy only. Use `-Method Head` to omit the POST body or `-UseEndpointAsProbe` to preflight the endpoint authority. For a minimal report use `-Shareable`. It ignores curl startup files and isolates both routes from inherited proxy settings. A completed HTTP response (including a 4xx) demonstrates reachability only. The reported URL omits the path, query and fragment. No account, OAuth or model access is verified.

## Uninstall the legacy VBS launcher

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 📄 Disclaimer

Not affiliated with Google. This project only makes Antigravity use a proxy that is already running on your machine; it provides no proxy service.

License: [MIT](./LICENSE)
