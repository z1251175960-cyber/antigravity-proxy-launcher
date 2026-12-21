---
name: antigravity-proxy-launcher
description: Fix Antigravity sign-in failing with "There was an unexpected issue setting up your account" / `Post "https://oauth2.googleapis.com/token": dial tcp ...:443: connectex` on Windows, by launching Antigravity through a VBS that injects proxy environment variables into its process tree only. Use when Antigravity login, token refresh or agent requests time out while a local proxy (Clash, v2rayN, ...) is running.
---

# Antigravity Proxy Launcher

Antigravity's UI (Electron) follows the Windows system proxy, but its Go backend `resources\bin\language_server.exe` only reads `HTTP_PROXY` / `HTTPS_PROXY`. The browser sign-in succeeds, then the backend's direct POST to `oauth2.googleapis.com/token` times out. The fix sets those variables in a launcher process (`Antigravity-Proxy.vbs`) so only Antigravity and its children inherit them.

All scripts live in `scripts/` next to this file. Run them with `powershell -NoProfile -ExecutionPolicy Bypass -File <script>`.

This checkout also contains `scripts/Start-AntigravityWithCurrentProxy.ps1`. Prefer it on machines where Clash/v2rayN ports can change: it discovers the current local listener at launch time, verifies the owning proxy process, and injects the variables directly into the Antigravity process without changing the parent shell or persistent environment.

## Steps

1. **Find the proxy port.** Ask the user, or read it from their proxy client (Clash / Clash Verge / FlClash default `7890`, v2rayN `10808`/`10809`). Done when you have a URL like `http://127.0.0.1:7890`.
2. **Diagnose.** Run `diagnose.ps1 -Proxy <url>`. Done when the verdict line is printed:
   - `direct FAIL` + `proxy OK` → this skill applies, continue.
   - `direct OK` → this unauthenticated endpoint request completed. It does not verify OAuth, account access or the full application path.
   - `proxy FAIL` or `proxy SKIP` → inspect proxy selection, protocol error code and curl exit code before concluding the port is wrong.
3. **Install.** Run `install.ps1 -Proxy <url>`. It writes `%APPDATA%\Antigravity\Antigravity-Proxy.vbs`, backs up any existing launcher/shortcut to `*.bak`, and creates the desktop shortcut `Antigravity.lnk` → `wscript.exe "<vbs>"`. Add `-ReplaceStartMenu` if the user launches from the Start Menu. Done when it prints `Done.`
4. **Relaunch.** The user must fully quit Antigravity (tray → Quit, or end every `Antigravity.exe` in Task Manager), then open it from the new shortcut. A running instance absorbs the new launch without the variables. Restarting Antigravity kills the current agent session, so hand this step to the user.
5. **Verify.** The user signs in; success is the browser page "您已成功完成身份认证 / You have successfully authenticated" and the app proceeds past the error screen.

## Reference

- Options of `install.ps1`: `-AppDir` (custom install folder), `-ExtraArgs` (defaults to the Start Menu shortcut's args, e.g. `--remote-debugging-port=0`), `-Target`, `-NoShortcut`, `-SkipProxyCheck`.
- `NO_PROXY=localhost,127.0.0.1,::1` keeps the UI ↔ language server traffic local; keep it when editing the VBS.
- Uninstall: `uninstall.ps1` restores the `.bak` shortcuts and deletes the launcher. No system or user environment variable is ever changed.
- Dynamic local-port launcher: `Start-AntigravityWithCurrentProxy.ps1 -ValidateOnly` checks the live listener without starting Antigravity; omit `-ValidateOnly` to launch it. It refuses existing Antigravity processes and does not force-close them.
- Optional desktop entry: preview with `install-auto.ps1 -WhatIf`, then run it to create the separate `Antigravity (Auto Proxy).lnk`; remove only that entry with `uninstall-auto.ps1`. Never replace the original shortcut unless the user explicitly asks.
- Alternative when the user prefers not to use a launcher: proxy client TUN mode, which captures all traffic system-wide.
