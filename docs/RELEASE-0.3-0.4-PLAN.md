# Release plan: v0.3 and v0.4

This project is maintained as a downstream enhancement fork of `gdSHAY/antigravity-proxy-launcher`.

## Upstream review baseline

On 2026-12-20, `git fetch upstream --prune` found no upstream commits after `2e91fe4` (`chore: force CRLF for vbs/ps1 (WSH/PowerShell friendly)`). The downstream fork remains based on the upstream code and keeps all enhancements in this repository.

## v0.3 series — discovery and diagnostics

- `v0.3.0`: publish the two-series roadmap and release metadata conventions.
- `v0.3.1`: make `-ValidateOnly` independent of a running Antigravity instance.
- `v0.3.2`: harden host and TCP-port validation.
- `v0.3.3`: discover verified listeners owned by a supported proxy process.
- `v0.3.4`: respect the Windows `ProxyEnable` switch and parse proxy mappings safely.
- `v0.3.5`: expose detailed proxy validation results for diagnostics.
- `v0.3.6`: make status diagnostics honor launcher configuration without leaking values.
- `v0.3.7`: add JSON argument-list input for safe public invocation.
- `v0.3.8`: make proxy validation timeout configurable and bounded.
- `v0.3.9`: add deterministic protocol-test fixtures to the regression suite.
- `v0.3.10`: add a release gate that combines tests, parse checks, and manifest generation.

## v0.4 series — launch and maintenance quality

- `v0.4.0`: add a versioned configuration schema while preserving old configs.
- `v0.4.1`: validate remote proxies by protocol instead of trusting a TCP address.
- `v0.4.2`: improve listener fallback and owner diagnostics.
- `v0.4.3`: expand safe Antigravity discovery to registry App Paths and installed variants.
- `v0.4.4`: make Chromium bypass policy configurable and validated.
- `v0.4.5`: add structured launcher output for automation.
- `v0.4.6`: add diagnostic endpoint/timeout controls with safe defaults.
- `v0.4.7`: harden shortcut installation and backup handling.
- `v0.4.8`: add offline configuration and manifest regression coverage.
- `v0.4.9`: extend CI to PowerShell 5.1/7 and release-gate checks.
- `v0.4.10`: publish final documentation, release manifest, and verification record.

Every version is a separate commit and annotated tag. Each release is tested locally before the branch and tag are pushed to the personal fork.
