# Release plan: v0.5 and v0.6

On 2026-12-20, `git fetch upstream --prune` found no commits after upstream `2e91fe4`. This is a new downstream maintenance series on the personal fork, not a rewrite of the upstream repository.

## v0.5 series — protocol and discovery correctness

- `v0.5.0`: record the second-round scope and compatibility policy.
- `v0.5.1`: make protocol handshakes resilient to partial TCP reads with bounded buffers.
- `v0.5.2`: classify HTTP/SOCKS5 probe outcomes with stable error codes.
- `v0.5.3`: parse `netstat` TCPv4/TCPv6 listener rows more defensively.
- `v0.5.4`: accept quoted numeric Clash ports while enforcing the valid port range.
- `v0.5.5`: add executable-path evidence to proxy owner validation.
- `v0.5.6`: preserve all discovery sources when duplicate candidates collapse.
- `v0.5.7`: expose detailed listener validation in status JSON without secrets.
- `v0.5.8`: make the HTTP CONNECT probe target configurable and strictly validated.
- `v0.5.9`: merge Windows `ProxyOverride` entries into child-process `NO_PROXY` safely.
- `v0.5.10`: add offline regression coverage for the complete discovery/protocol round.

## v0.6 series — configuration and operations quality

- `v0.6.0`: record the third-round scope and release verification policy.
- `v0.6.1`: bound configuration and runtime file reads to prevent oversized input failures.
- `v0.6.2`: retry transient locked configuration reads without masking malformed JSON.
- `v0.6.3`: add a structured launcher result helper for consistent text/JSON fields.
- `v0.6.4`: improve `NO_PROXY` normalization and wildcard/duplicate handling.
- `v0.6.5`: make `install-auto.ps1 -WhatIf` usable without an installed executable.
- `v0.6.6`: add shortcut ownership inspection and a safe dry-run report.
- `v0.6.7`: add a compact diagnostic summary mode for support tickets.
- `v0.6.8`: add a workflow/static release check independent of GitHub runners.
- `v0.6.9`: extend the release gate with tag/version and clean-tree checks.
- `v0.6.10`: finalize documentation, manifest, verification report, and formal release.

Each version is a separate commit and annotated tag. Local PowerShell 5.1/7 tests, diff checks, and the release gate run before the corresponding branch/tag push.
