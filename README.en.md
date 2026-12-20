<div align="center">

<h1>Antigravity Proxy Launcher</h1>

<b>Fix Google Antigravity's "There was an unexpected issue setting up your account" sign-in error</b><br>
A tiny VBS launcher that injects proxy variables <b>into Antigravity's process tree only</b> - no system changes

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

The launcher sets the variables inside its own `wscript.exe` process (`WScript.Shell.Environment("PROCESS")`) and then starts `Antigravity.exe`, which - together with `language_server.exe` - inherits them. `NO_PROXY=localhost,127.0.0.1,::1` keeps local UI ↔ backend traffic direct. Nothing is written to the registry or to user/system environment variables, so git, npm, pip and everything else are untouched.

## Downstream Windows enhancements

This fork keeps the upstream VBS launcher and adds a PowerShell launcher that discovers and actively validates the current local proxy. It supports Clash/V2Ray-style runtime listener discovery, process ownership checks, HTTP CONNECT/SOCKS5 handshakes, registry App Paths executable discovery, per-process environment injection, Chromium proxy flags, strict `launcher.local.json` schema validation, structured JSON diagnostics, safe JSON argument lists, and a PowerShell 5.1/7 regression suite. Explicit `-AllowRemoteProxy` endpoints are still required to complete a protocol handshake.

Current downstream release: `v1.2.19`. Discovery also considers process proxy
environment variables, while structured status/launcher/diagnose output exposes
canonical proxy identity and bounded discovery evidence. This fork does not
claim Antigravity account, OAuth, model, or external provider availability.

For machine-readable validation:

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Start-AntigravityWithCurrentProxy.ps1 -ValidateOnly -AsJson
```

See [`docs/TESTING.md`](./docs/TESTING.md) for the cross-version release gate and [`docs/GITHUB-UPSTREAM.md`](./docs/GITHUB-UPSTREAM.md) for the upstream/fork boundary.

## 📥 Install

```powershell
git clone https://github.com/gdSHAY/antigravity-proxy-launcher.git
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

## 🩺 Diagnose

`diagnose.ps1` sends the failing request (`POST https://oauth2.googleapis.com/token`) with `curl.exe` - which, like Go, ignores the system proxy - once directly and once through your proxy. `direct FAIL` + `proxy OK` is exactly the case this launcher fixes.

## 🧹 Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 📄 Disclaimer

Not affiliated with Google. This project only makes Antigravity use a proxy that is already running on your machine; it provides no proxy service.

License: [MIT](./LICENSE)
