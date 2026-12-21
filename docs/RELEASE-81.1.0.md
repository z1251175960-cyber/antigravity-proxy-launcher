# Release v81.1.0

This release updates the actual Windows launcher, not just the historical maintenance checks. Upstream `gdSHAY/antigravity-proxy-launcher` remains at `2e91fe4af33b40e42eb12eec076d91963779f20b`. The fixed-port VBS and original install/uninstall scripts are unchanged.

## For users

This tag is retained for audit only. Windows PowerShell 5.1 failed the curl route assertion in [CI](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/actions/runs/50757315091). It was not published as a GitHub Release. Use [v81.1.2](RELEASE-81.1.2.md) instead. Before launching, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -SkipAppCheck -AsJson
```

- Default startup no longer fails on a null argument list. `-ArgumentsJson` takes precedence over configuration; singleton strings, empty strings, Unicode and embedded Windows quoting are preserved.
- Listener evidence is scoped to the destination address, port and owner. Unreadable executable paths are not reported as verified. TCP, TLS and all reply fragments share the configured per-candidate deadline.
- Launcher and status output use the selected validation, including HTTP 407 and SOCKS5 rejection codes, instead of repeating probes. `proxyValidationMode` distinguishes protocol-only evidence from a verified local listener.
- Diagnostics force the expected curl routes, suppress startup files, omit private URL components and require a successful curl exit. Dynamic shortcuts retain custom installation paths and can only be removed by a matching checkout.

## Compatibility and rollback

Keep the existing `SchemaVersion: 1` configuration. Specify proxy ports explicitly; userinfo, non-root paths and malformed JSON are not accepted. Explicitly missing files and invalid configuration now prevent discovery instead of silently using defaults. Use `-NoConfig` to isolate a configuration problem. `healthCriteria` and `proxySources` remain arrays even with zero or one value. Diagnostic `url` now contains the origin only.

Use the original directory's `uninstall-auto.ps1` before moving an installed shortcut. To roll back, keep the old installation folder and local configuration, and switch back to that folder or the [previous tagged source](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/tree/v81.0.10). No global environment changes are required.

## Verification

See [TESTING.md](TESTING.md) for the dual-host gate, isolated fixtures, optional real proxy check and portable package verification. Source inventories hash checkout bytes, not ZIP containers. Compare the archive itself against the checksum attached to the release.

Passing these checks is not evidence of successful Antigravity sign-in, OAuth token exchange, model access or third-party service availability.
