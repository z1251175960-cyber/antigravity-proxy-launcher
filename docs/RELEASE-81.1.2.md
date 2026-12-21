# Release v81.1.2

## Windows users

Download [the portable Windows ZIP](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/releases/download/v81.1.2/antigravity-proxy-launcher-v81.1.2-windows.zip), extract all 12 files to a stable directory and open PowerShell there. See [the included guide](WINDOWS.md) for configuration, launch and shortcut commands.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -SkipAppCheck -AsJson
```

This is a proxy-only check. It does not start Antigravity or establish sign-in, OAuth or model availability.

### Changes since v81.0.10

- Normal startup handles an empty argument list. Explicit JSON arguments override configuration, preserving empty strings, quoting, Unicode and trailing backslashes.
- Invalid explicit configurations stop discovery. Status reports stable error codes and distinguishes protocol-only checks from evidence of local listener ownership.
- IPv4/IPv6 discovery checks the destination address, port and owner together. TCP, TLS and fragmented reads share one per-candidate deadline. The selected handshake is reused rather than repeated.
- Diagnostics isolate direct and proxied routes even under `NO_PROXY=*`. A UTF-8 console preamble no longer breaks Windows PowerShell curl input. Reports omit private URL components.
- Shortcuts keep explicit app paths and must match their installation before removal. The portable package excludes local settings, test tools and release history.

Keep your existing `SchemaVersion: 1` configuration separate from downloaded files. Use explicit proxy ports, without credentials, paths or queries. To roll back, uninstall any shortcut from the directory that created it and return to the previous folder or [v81.0.10 source](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/tree/v81.0.10). The original upstream VBS installer is available in the full source.

## Release verification

The [v81.1.0 tag](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/actions/runs/50757315091) exposed a Windows PowerShell curl stdin issue. The fix passed both Windows jobs in [v81.1.1](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/actions/runs/50758796839), but checkout v4 replaced the runner's local tag object with its target commit during a second fetch. The remote annotated tag remained intact. Neither tag was rewritten or promoted.

The workflow now pins [actions/checkout v7.0.1](https://github.com/actions/checkout/releases/tag/v7.0.1), which [compares the target commit](https://github.com/actions/checkout/blob/3d3c42e5aac5ba805825da76410c181273ba90b1/src/ref-helper.ts#L182-L189). It checks the event SHA and requires the original annotated object. A disposable Git fixture rejects a lightweight ref even when the commit and title match, and rejects an alias of a differently named tag.

See [TESTING.md](TESTING.md) for reproduction. `SHA256SUMS.txt` covers the downloadable assets except itself. `release-manifest.json` describes the extracted `*-source.zip`, not the smaller portable package, GitHub-generated archives or a checkout with different line endings.
