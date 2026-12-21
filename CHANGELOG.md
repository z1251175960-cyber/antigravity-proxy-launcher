# Changelog

All notable changes to this project are documented here.

## 2.0.0 - 2026-12-20

- Opened the ten-major, one-hundred-minor maintenance program covering
  configuration contracts, proxy diagnostics, launcher safety, release
  integrity, CI policy, provenance, portability, documentation, and final
  integration.

## 2.0.1 - 2026-12-20

- Added the maintenance contract test harness and a reusable optional-text
  normalization contract.

## 1.3.11 - 2026-12-20

- Expanded JSON argument-list compatibility tests for empty arrays, escaped
  quotes/backslashes, objects, null values, and malformed JSON.
- Normalized empty JSON-array handling across Windows PowerShell and
  PowerShell 7.

## 1.3.12 - 2026-12-20

- Expanded Windows command-line quoting regression coverage for empty values,
  trailing backslashes, and embedded quotes.

## 1.3.13 - 2026-12-20

- Strengthened release-manifest regression checks for normalized relative paths
  and LF-based canonical content hashing.
- Made release-manifest ordering ordinal and cross-PowerShell deterministic,
  avoiding culture-dependent path ordering in the content digest.

## 1.3.14 - 2026-12-20

- Release metadata now reports and validates the versioned tag-name and
  annotated-tag subject contracts.

## 1.3.15 - 2026-12-20

- Added GitHub Actions concurrency cancellation and a static policy check for
  the workflow concurrency contract.

## 1.3.16 - 2026-12-20

- Added per-job workflow timeouts and static checks that keep CI permissions
  read-only.

## 1.3.17 - 2026-12-20

- Repository health JSON now reports origin/upstream remote URLs and an
  explicit remote-provenance state.

## 1.3.18 - 2026-12-20

- Cross-PowerShell JSON contract checks now compare nested object and array
  paths, not only top-level property names.

## 1.3.19 - 2026-12-20

- Added version/documentation consistency checks for release notes, changelog
  headings, and the testing guide.

## 1.3.20 - 2026-12-20

- Closed the 1.3 series with the clean-tree/tag release gate and documented
  the required GitHub Actions and Release evidence.

## 1.3.10 - 2026-12-20

- Expanded offline listener-parser coverage for localized LISTEN output,
  wildcard IPv6 listeners, and malformed process IDs.

## 1.3.9 - 2026-12-20

- Discovery attempts now flatten owner process name/ID, path verification, and
  listener count while retaining nested validation evidence.

## 1.3.8 - 2026-12-20

- Status JSON now reports deterministic `NO_PROXY` token count and the three
  required local bypass-token presence flags without echoing token values.

## 1.3.7 - 2026-12-20

- Launcher JSON now lists the proxy environment variable names injected into
  the child process, without exposing their values.

## 1.3.6 - 2026-12-20

- Added a bounded configuration error context category for metadata and status
  JSON, avoiding another copy of potentially sensitive raw input.

## 1.3.5 - 2026-12-20

- Probe-target errors now take precedence over the generic configuration error
  family, including when the configuration loader wraps the original message.

## 1.3.4 - 2026-12-20

- Diagnose JSON now reports safe endpoint scheme/host/port metadata and query
  or fragment presence without echoing the full URL or path contents.

## 1.3.3 - 2026-12-20

- Status JSON now flattens the selected listener validation reason, owner, and
  listener count for automation while retaining the full nested object.

## 1.3.2 - 2026-12-20

- Successful structured launcher JSON now includes the detailed
  `proxyValidation` result used for the final protocol check.
- The field is diagnostic-only and does not expose proxy credentials.

## 1.3.1 - 2026-12-20

- Explicit proxy failures now preserve the detailed protocol code when a
  listener exists but rejects HTTP/SOCKS5 validation.
- Missing-listener and unrecognized-owner compatibility messages remain
  unchanged.

## 1.3.0 - 2026-12-20

- Opened the next downstream maintenance series for validation error context,
  safe structured output, and CI/release hardening.

## 1.2.20 - 2026-12-20

- Closed the v1.2 twenty-release maintenance round with the final local gate,
  annotated-tag, Actions, and GitHub Release verification checklist.
- The project boundary remains proxy transport/diagnostics only; no account,
  OAuth, model, or external provider availability is inferred.

## 1.2.19 - 2026-12-20

- Synchronized Chinese/English operator documentation with the v1.2 release
  series and its cross-version release evidence workflow.

## 1.2.18 - 2026-12-20

- Discovery reports now aggregate protocol failure codes in deterministic key
  order, making fleet diagnostics easier to consume without re-scanning every
  attempt.

## 1.2.17 - 2026-12-20

- Repository health now reports tags pointing at HEAD and a normalized
  upstream relation (`in_sync`, `ahead`, `behind`, `diverged`, or unavailable).

## 1.2.16 - 2026-12-20

- Diagnose JSON now includes the selected proxy's canonical identity,
  transport scheme, and port alongside the existing display URL.

## 1.2.15 - 2026-12-20

- Configuration metadata now reports the canonical explicit proxy endpoint,
  identity, and transport scheme without performing a network probe.
- Auto proxy selection keeps these fields null until a candidate is selected.

## 1.2.14 - 2026-12-20

- Bounded discovery report work with a `MaxCandidates` limit (default 256).
- Reports expose the limit, the pre-limit candidate count, and whether
  truncation occurred.

## 1.2.13 - 2026-12-20

- Discovery attempts now carry a stable one-based ordinal and source count.
- Existing candidate ordering and validation details remain unchanged.

## 1.2.12 - 2026-12-20

- Structured launcher results now include the canonical proxy identity and the
  number of discovery sources merged into the selected candidate.
- Existing `proxyUrl`, source, port, and transport fields remain unchanged.

## 1.2.11 - 2026-12-20

- Auto-discovery now considers process proxy variables (`HTTP_PROXY`,
  `HTTPS_PROXY`, and `ALL_PROXY`, including lowercase forms).
- Existing loopback-only, credential-free, and protocol-validation policies
  still apply; remote environment values are ignored by default.

## 1.2.10 - 2026-12-20

- The cross-version release gate now runs the JSON contract probe whenever
  `-RunBothPowerShell` is selected.
- The GitHub release-gate job opts into both PowerShell hosts explicitly.

## 1.2.9 - 2026-12-20

- Added `Test-JsonContract.ps1` to compare structured status and launcher-error
  property contracts between Windows PowerShell 5.1 and PowerShell 7.
- Dynamic values are intentionally excluded; schema version and result type
  remain part of the cross-host contract.

## 1.2.8 - 2026-12-20

- Workflow validation now reports required job presence and the release-gate
  dependency relationship as structured fields.
- The static policy still avoids dynamic shell expressions and unsafe
  `pull_request_target` triggers.

## 1.2.7 - 2026-12-20

- Release metadata now reports whether a tag is annotated and exposes its
  subject for audit-friendly verification.
- `-RequireTag` continues to reject lightweight or non-HEAD tags.

## 1.2.6 - 2026-12-20

- Added regression coverage for the opt-in timestamped release manifest mode.
- The test confirms timestamped manifests are explicitly non-deterministic and
  contain a parseable UTC timestamp.

## 1.2.5 - 2026-12-20

- Added explicit `healthCriteria` and `healthChecks` metadata to status JSON.
- `-SkipAppCheck` now reports only the proxy protocol criterion, while the
  default scope reports both app discovery and proxy protocol checks.

## 1.2.4 - 2026-12-20

- Canonicalized `NO_PROXY` tokens with case-insensitive deduplication and
  deterministic ordinal ordering before child-process injection.
- Kept Windows bypass entries and the current process value in the same safe
  normalization path.

## 1.2.3 - 2026-12-20

- Added `protocolStatusCode` metadata to protocol, listener-validation,
  discovery, and status JSON for HTTP proxy responses.
- The field remains null for SOCKS5 and transport-level failures.

## 1.2.2 - 2026-12-20

- Added an offline SOCKS5 `0x02` authentication-required fixture.
- Kept credentialed proxy URLs rejected and mapped the handshake to the same
  stable `proxy_auth_required` launcher error family.

## 1.2.1 - 2026-12-20

- Classified HTTP `407 Proxy Authentication Required` as a stable proxy authentication error.
- Added a deterministic offline HTTP authentication-rejection fixture to the regression suite.

## 1.2.0 - 2026-12-20

- Opened the v1.2 discovery/regression series after closing v1.1.
- Kept upstream read-only and fork-only publication provenance unchanged.

## 1.1.10 - 2026-12-20

- Closed the v1.1 transport/status series with release verification guidance.
- The series remains limited to launcher behavior and structured diagnostics;
  it does not claim external account, OAuth, model, or provider availability.

## 1.1.9 - 2026-12-20

- Added stable discovery summary fields: rejected count, accepted-candidate
  presence, and an explicit all-candidates-rejected flag.
- Existing attempt details and candidate ordering are unchanged.

## 1.1.8 - 2026-12-20

- Added the canonical selected proxy identity to status output.
- The identity follows discovery deduplication rules and is null when no
  candidate is selected.

## 1.1.7 - 2026-12-20

- Corrected status health semantics for `-SkipAppCheck`: the result now uses a
  `proxy_only` scope and can be healthy without an installed Antigravity app.
- Default status checks retain the stricter `app_and_proxy` scope.

## 1.1.6 - 2026-12-20

- Added `configErrorCode` to status JSON so an invalid optional config is
  machine-classifiable without parsing the full error text.
- Status remains diagnostic and continues to fall back to safe defaults after a
  configuration load failure.

## 1.1.5 - 2026-12-20

- Added a non-secret `errorCode` to configuration metadata when a local config
  exists but cannot be loaded.
- Invalid configuration metadata now distinguishes a configuration problem
  from an absent file without changing the existing `error` detail.

## 1.1.4 - 2026-12-20

- Extended `Get-LauncherErrorCode` with stable categories for TLS handshake,
  proxy timeout, and TCP connect failures.
- The mapping remains non-secret and additive to the existing human-readable
  error details.

## 1.1.3 - 2026-12-20

- Added additive `TransportScheme`/`transportScheme` metadata to protocol,
  listener, discovery, launcher, and status results.
- Existing protocol labels remain unchanged (`http` still identifies CONNECT),
  while callers can now distinguish HTTP from HTTPS transport.

## 1.1.2 - 2026-12-20

- Added canonical TLS server-name normalization for HTTPS proxy handshakes.
- DNS names are lower-cased and IPv6 literals are passed without URI brackets,
  preventing SNI/certificate lookup errors for bracketed proxy endpoints.

## 1.1.1 - 2026-12-20

- Added isolated Windows `ProxyServer` entry parsing and preserved the
  `https=` transport scheme instead of silently downgrading it to HTTP.
- SOCKS variants are normalized to the supported `socks5` candidate scheme;
  unqualified entries retain the existing HTTP default.

## 1.1.0 - 2026-12-20

- Opened the v1.1/v1.2 maintenance round for proxy transport semantics, status
  correctness, regression depth, and release tooling quality.
- Refreshed upstream immediately before this baseline; no new upstream commit
  was available to merge.

## 1.0.12 - 2026-12-20

- Fixed the CI-only release-gate regression caused by relying on the
  host-specific `powershell.exe -?` help rendering.
- The cross-version option check now reads the checked-in script source while
  the actual release gate continues to execute both PowerShell hosts.

## 1.0.11 - 2026-12-20

- Fixed the cross-version repository-health regression exposed by GitHub
  Actions checkouts that do not contain the optional `upstream/main` ref.
- Local checkouts still verify origin/upstream divergence when the ref exists;
  CI checkouts now validate the intentional empty optional fields instead.

## 1.0.10 - 2026-12-20

- Closed the v1.0 stable-operations series and recorded the final clean-tree,
  annotated-tag, dual-PowerShell, workflow, and deterministic-manifest gate.
- The complete v0.9.1–v0.9.10 and v1.0.1–v1.0.10 round is now represented by
  20 separate incremental commits and tags.

## 1.0.9 - 2026-12-20

- Added `Test-Release.ps1 -RunBothPowerShell` to run the launcher contract
  suite under both Windows PowerShell 5.1 and PowerShell 7 when both hosts are
  installed.
- Release JSON now records the exact test host paths used by the gate.

## 1.0.8 - 2026-12-20

- Upgraded release manifests to schema 2 with file count, root name, and a
  deterministic content digest over the sorted file inventory.
- Generated timestamps are now opt-in via `-IncludeGeneratedAtUtc`; default
  manifests are reproducible while retaining the optional timestamp for human
  exports.

## 1.0.7 - 2026-12-20

- Added a stable JSON error envelope for `Start-AntigravityWithCurrentProxy.ps1
  -AsJson` failures, including schema version, error code, and redacted
  diagnostic message.
- Human-readable mode keeps the existing terminating-error behavior and exit
  semantics.

## 1.0.6 - 2026-12-20

- Made workflow policy checks require full checkout history and the clean-tree
  release gate.
- Added a static guard against the broader `pull_request_target` trigger while
  retaining ordinary `push` and `pull_request` validation.

## 1.0.5 - 2026-12-20

- Extended repository health JSON with optional remote availability and
  `aheadOfUpstream`/`behindUpstream` divergence counts.
- Missing `upstream/main` remains non-fatal for GitHub checkouts while local
  branches still report their available origin metadata.

## 1.0.4 - 2026-12-20

- Added `configPathResolved` to status output so relative/default paths can be
  audited against the actual file location.
- The original `configPath` field remains unchanged for compatibility.

## 1.0.3 - 2026-12-20

- Added `Get-AntigravityProxyStatus.ps1 -SkipAppCheck` for environments that
  only need network diagnostics and do not have Antigravity installed.
- JSON status output records `appCheckSkipped` so callers can distinguish an
  intentional omission from a failed executable lookup.

## 1.0.2 - 2026-12-20

- Added `diagnose.ps1 -ProxyTimeoutMilliseconds` so proxy discovery and curl
  request timeouts are independently controlled.
- The explicit proxy timeout is validated by the shared safety bound and is
  reported in JSON diagnosis output.

## 1.0.1 - 2026-12-20

- Added `resultSchemaVersion: 1` and a stable `resultType` to launcher, status,
  and JSON diagnosis results.
- The marker is additive and allows automation to reject an incompatible
  future schema without parsing human-readable output.

## 1.0.0 - 2026-12-20

- Opened the stable-operations series for versioned JSON contracts, explicit
  diagnostic controls, and reproducible release artifacts.
- Preserved the v0.9 transport behavior and the upstream/fork provenance
  boundary.

## 0.9.10 - 2026-12-20

- Closed the v0.9 transport-and-diagnostics series with a reproducible
  verification record and updated testing guidance.
- The release boundary remains limited to local launcher behavior and does not
  assert external account, OAuth, model, or provider availability.

## 0.9.9 - 2026-12-20

- Classified HTTPS TLS/certificate/handshake failures separately from generic
  probe exceptions, and recognized timeout failures explicitly.
- Added a regression negative fixture proving plaintext responses cannot pass
  HTTPS validation.

## 0.9.8 - 2026-12-20

- Extended configuration metadata with a redacted effective policy summary:
  auto/explicit selection, remote-proxy permission, Chromium proxy state, and
  normalized probe target.
- Proxy URL values and credentials remain excluded from metadata output.

## 0.9.7 - 2026-12-20

- Made an empty `netstat.exe` listener result a valid empty observation instead
  of an exception.
- Discovery and listener validation can now report `no_listener` distinctly
  from an unavailable listener API.

## 0.9.6 - 2026-12-20

- Added a canonical proxy candidate identity helper and used it for duplicate
  merging and discovery reports.
- Identity normalization is limited to scheme, host, IPv6 formatting, and port;
  source evidence remains aggregated in first-seen order.

## 0.9.5 - 2026-12-20

- Status JSON now keeps both the caller/configuration probe target and its
  normalized form, making IPv6 compression and hostname lower-casing explicit.
- Existing `proxyProbeTarget` output remains compatible and continues to carry
  the effective target string.

## 0.9.4 - 2026-12-20

- Added monotonic elapsed-millisecond measurements to discovery reports and
  individual validation attempts.
- Timing is diagnostic metadata only and does not alter candidate ordering or
  timeout behavior.

## 0.9.3 - 2026-12-20

- Added scheme, protocol, protocol-code, and validation-reason fields to each
  proxy discovery attempt while retaining the full validation object.
- Discovery JSON now explains transport failures without exposing proxy
  credentials.

## 0.9.2 - 2026-12-20

- Centralized the 100–10000 ms proxy timeout safety bound and applied it to
  protocol checks, listener validation, discovery reports, and auto-selection.
- Added regression coverage for both rejected and accepted timeout values.

## 0.9.1 - 2026-12-20

- Fixed HTTPS proxy validation to negotiate TLS before sending an HTTP CONNECT
  request.
- Plaintext services advertised as `https://` are now rejected instead of
  being reported as valid proxy transports.

## 0.9.0 - 2026-12-20

- Opened the transport-correctness and diagnostics series for the next 20
  incremental downstream releases.
- Recorded the refreshed upstream boundary and the per-version test, tag, and
  fork-push policy.

## 0.8.11 - 2026-12-20

- Fixed the repository health summary to tolerate a missing optional `upstream/main` ref in GitHub Actions checkouts.
- Preserved strict failure behavior for required local Git metadata while treating absent optional remotes as empty fields.

## 0.8.10 - 2026-12-20

- Finalized the second series and the complete 20-increment maintenance round with release documentation, manifest boundaries, and tagged verification instructions.
- Consolidated the final evidence boundary: local launcher correctness is verified, while account, OAuth, model, and external-provider availability remain outside the release claim.

## 0.8.9 - 2026-12-20

- Added `Test-ReleaseMetadata.ps1` to validate the semantic version, matching changelog entry, local tag metadata, and optional tag-to-HEAD relationship without fetching the network.
- Release metadata checks distinguish a missing tag from a non-annotated or stale tag and produce machine-readable JSON.

## 0.8.8 - 2026-12-20

- Extended the compatibility regression suite to verify that minimal legacy `launcher.local.json` files still receive schema-1 defaults.
- Kept new diagnostics and normalization fields additive so existing configurations remain usable without migration.

## 0.8.7 - 2026-12-20

- Added `Get-RepositoryHealth.ps1` for offline JSON/text summaries of version, Git heads, branch, clean-tree state, tracked files, and tags.
- The health report reads local Git metadata only and does not perform a network fetch or expose credentials.

## 0.8.6 - 2026-12-20

- Expanded the offline workflow check to require explicit push/pull-request triggers, read-only contents permission, and the launcher regression command.
- Added regression coverage for a complete workflow policy result.

## 0.8.5 - 2026-12-20

- Hardened release manifest generation so an output path inside the repository is excluded even on repeated runs.
- Kept `.git`, `output`, local configuration, backup files, and generated manifest exclusions explicit and case-insensitive for the output path.

## 0.8.4 - 2026-12-20

- Added `uninstall-auto.ps1 -AsJson` for a machine-readable shortcut removal/dry-run result.
- JSON dry runs avoid mutating the desktop and report ownership, action, and retained backup metadata without emitting human text.

## 0.8.3 - 2026-12-20

- Added `Get-DesktopShortcutPath` to reject absolute paths, path separators, invalid filename characters, and non-`.lnk` shortcut names.
- Shortcut install, uninstall, and metadata inspection now share the same desktop-boundary validation.

## 0.8.2 - 2026-12-20

- Normalized proxy probe hostnames case-insensitively and compressed valid IPv6 probe targets before use.
- Added regression coverage for uppercase DNS names and expanded IPv6 loopback input.

## 0.8.1 - 2026-12-20

- Made proxy candidate merging explicitly preserve first-seen discovery order while still aggregating duplicate sources.
- Added a regression assertion for stable candidate ordering across PowerShell versions.

## 0.8.0 - 2026-12-20

- Opened the deterministic-operations and release-quality series for the second half of the 20-increment round.
- Preserved the `v0.7` diagnostics behavior while recording the `v0.8.1`–`v0.8.10` compatibility scope.

## 0.7.10 - 2026-12-20

- Closed the `v0.7` series with release verification documentation covering the diagnostics and input-quality changes.
- Recorded the reproducible PowerShell 5.1/7, workflow, clean-tree, tag, and manifest verification commands.

## 0.7.9 - 2026-12-20

- Added offline coverage for empty/unknown error-code mapping and a structured status response when an explicit loopback listener is unavailable.
- The regression suite now verifies both human-readable proxy failure detail and the stable machine-readable `proxyErrorCode`.

## 0.7.8 - 2026-12-20

- Added `Get-LauncherErrorCode` with stable non-secret categories for proxy discovery, protocol, configuration, probe-target, and bypass-list failures.
- Status JSON now includes `proxyErrorCode` without replacing the human-readable diagnostic detail.

## 0.7.7 - 2026-12-20

- Added `Get-AntigravityProxyStatus.ps1 -IncludeDiscoveryReport` for opt-in per-candidate diagnostics.
- The default status output remains compact and avoids extra listener/protocol probes unless explicitly requested.

## 0.7.6 - 2026-12-20

- Added `Get-ProxyDiscoveryReport` with non-secret per-candidate source, protocol/listener validation, acceptance, and failure details.
- Discovery reports preserve candidate source aggregation while keeping proxy credentials and child-process environment values out of diagnostics.

## 0.7.5 - 2026-12-20

- Added `ConvertTo-ProxyEndpointDisplay` to produce a stable scheme/host/port display without replaying URI paths or user-info fields.
- Launcher, status, and endpoint diagnostics now share the same IPv4/IPv6-safe endpoint formatter.

## 0.7.4 - 2026-12-20

- Added `Get-LauncherConfigMetadata` for non-secret configuration existence, size, timestamp, schema, and load-error reporting.
- The metadata helper never returns proxy URLs, arguments, credentials, or other configuration values.

## 0.7.3 - 2026-12-20

- Added `ConvertTo-ChromiumBypassList` to normalize comma/semicolon-separated bypass tokens, remove case-insensitive duplicates, and reject quote/newline injection.
- Launcher configuration, startup arguments, and status output now use the same effective bypass representation.

## 0.7.2 - 2026-12-20

- Stopped retrying deterministic oversized configuration/runtime file failures; transient lock and I/O failures still use the bounded retry policy.
- Extended the oversized-file regression to exercise the maximum retry count without masking the size-limit error.

## 0.7.1 - 2026-12-20

- Added `Get-LauncherVersion` to read the bounded, semantic `VERSION` value consistently across launcher and status scripts.
- Added regression coverage for the shared version metadata boundary.

## 0.7.0 - 2026-12-20

- Opened the next downstream maintenance round for diagnostics, input normalization, deterministic operations, and release quality.
- Recorded the 20-increment scope for `v0.7.1`–`v0.7.10` and `v0.8.1`–`v0.8.10`.

## 0.6.11 - 2026-12-20

- Fixed Windows PowerShell 5.1/7 CI failure when the Internet Settings registry key does not expose a `ProxyOverride` property.
- Added regression coverage so missing optional registry values are treated as an empty bypass list instead of causing strict-mode property errors.

## 0.6.10 - 2026-12-20

- Finalized the second downstream maintenance round with the current upstream snapshot, release documentation, and reproducible verification instructions.
- Added a release receipt that records the upstream baseline, fork commit/tag, test matrix, manifest scope, and the boundary between verified local behavior and unavailable external services.
- Kept the release gate, workflow check, and SHA-256 manifest generation suitable for offline verification without committing generated artifacts or local credentials.

## 0.6.9 - 2026-12-20

- Extended the release gate with optional clean-tree and annotated-tag-to-HEAD verification.
- GitHub release-gate runs now fail on unexpected checkout modifications before publishing artifacts.

## 0.6.8 - 2026-12-20

- Added `Test-Workflow.ps1` to validate the Windows CI job structure offline, including explicit PowerShell 5.1/7 jobs and release-gate dependencies.
- The check rejects the dynamic shell expression that previously caused GitHub workflow parsing failures.

## 0.6.7 - 2026-12-20

- Added `Get-AntigravityProxyStatus.ps1 -Compact` for one-line support-ticket summaries.
- Compact output reports health, app/proxy presence, protocol, stable code, and process count without persistent proxy values.

## 0.6.6 - 2026-12-20

- Added `Get-ShortcutMetadata.ps1` for a safe ownership/target inspection and JSON dry-run report before changing desktop shortcuts.
- The inspector refuses no files and reports only shortcut metadata, not proxy credentials or environment values.

## 0.6.5 - 2026-12-20

- Made `install-auto.ps1 -WhatIf` usable on machines without an installed Antigravity executable.
- Actual shortcut creation still resolves and validates the executable before writing the shortcut icon.

## 0.6.4 - 2026-12-20

- Normalized `NO_PROXY` from comma/semicolon-separated values with case-insensitive duplicate removal and newline rejection.
- Preserved wildcard bypass entries and Windows `ProxyOverride` tokens in child-process environment injection.

## 0.6.3 - 2026-12-20

- Added `New-LauncherResult` to centralize non-secret structured launch/validation fields across scripts and automation callers.
- The public launcher JSON now includes the effective probe target and all retained candidate sources consistently.

## 0.6.2 - 2026-12-20

- Added bounded retries for transient local configuration/runtime file locks before surfacing an I/O error.
- Malformed JSON remains a hard validation failure after the file is read; retries do not mask configuration errors.

## 0.6.1 - 2026-12-20

- Added bounded UTF-8 text reads for local JSON and Clash runtime files, with a 1 MiB default safety limit.
- Added an oversized-input regression test without changing normal configuration compatibility.

## 0.5.10 - 2026-12-20

- Completed the v0.5 offline regression round for candidate shape, strict probe-target configuration, source retention, and discovery metadata.
- Added `docs/PROTOCOL-DISCOVERY.md` describing the layered validation boundary and safe remote-proxy behavior.

## 0.5.9 - 2026-12-20

- Merged Windows Internet Settings `ProxyOverride` entries into child-process `NO_PROXY` while normalizing semicolon/comma separators and `<local>`.
- Fixed the v0.5.8 listener wrapper so configurable probe targets reach the detailed validation path.

## 0.5.8 - 2026-12-20

- Added strictly validated `ProxyProbeTarget` configuration/CLI support for choosing the HTTP CONNECT destination host and port.
- Corrected explicit proxy candidate shape so status JSON always includes `proxySources`; this also fixes the v0.5.7 strict-mode regression.

## 0.5.7 - 2026-12-20

- Added detailed listener validation and all discovered source metadata to status JSON.
- Diagnostics now distinguish proxy resolution, process ownership, listener addresses, and protocol outcome without exposing credentials.

## 0.5.6 - 2026-12-20

- Preserved every discovery source when duplicate proxy URLs collapse into one candidate.
- Added `Sources` metadata without changing the primary `Source` compatibility field.

## 0.5.5 - 2026-12-20

- Added executable-path evidence to supported proxy-process ownership checks while preserving compatibility when Windows denies path inspection.
- Listener diagnostics now report the owner executable path and whether the path/name check was verified.

## 0.5.4 - 2026-12-20

- Added safe parsing for quoted numeric Clash `mixed-port`, `port`, and `socks-port` values.
- Quoted and unquoted ports now share the same 1–65535 range validation before candidate creation.

## 0.5.3 - 2026-12-20

- Hardened `netstat.exe` parsing for `TCPv6`, bracketed IPv6 addresses, and localized/listening state variants.
- Added IPv4, IPv6, and invalid-row parser regression cases.

## 0.5.2 - 2026-12-20

- Added stable protocol outcome codes such as `tcp_connect_failed`, `http_auth_required`, and `socks5_handshake_rejected`.
- Status JSON now reports the proxy protocol code without exposing credentials or persistent proxy values.

## 0.5.1 - 2026-12-20

- Made HTTP status-line and SOCKS5 greeting reads tolerate fragmented TCP responses with bounded buffers.
- Added fragmented HTTP/SOCKS5 protocol fixtures to prevent regressions caused by assuming one `Read()` returns a complete response.

## 0.5.0 - 2026-12-20

- Opened the second downstream maintenance round covering protocol correctness, discovery evidence, and operational hardening.
- Recorded the v0.5/v0.6 scope and compatibility policy after the latest upstream fetch.

## 0.4.10 - 2026-12-20

- Finalized the second ten-version series and documented the complete 20-version maintenance rollout.
- Refreshed upstream/fork records, user documentation, testing instructions, and the v0.4.10 release checklist.

## 0.4.9 - 2026-12-20

- Extended GitHub Actions to run the suite under Windows PowerShell 5.1 and PowerShell 7.
- Added a dependent release-gate job covering syntax-safe diffs, semantic versioning, tests, and release-manifest boundaries.

## 0.4.8 - 2026-12-20

- Added offline regression coverage for the example configuration and release-manifest exclusion/relative-path rules.
- Added `docs/TESTING.md` with reproducible Windows PowerShell 5.1/7 and release-gate commands.

## 0.4.7 - 2026-12-20

- Hardened the dynamic shortcut installer with shared executable discovery, safe Windows argument quoting, and non-overwriting `.bak`, `.bak.1`, ... backups.
- Uninstall now reports all retained backup variants instead of assuming a single backup filename.

## 0.4.6 - 2026-12-20

- Added bounded `-RequestTimeoutSeconds` and an explicit HTTPS `-EndpointUrl` to `diagnose.ps1`.
- JSON diagnostics now identify the tested endpoint and timeout while retaining the no-credential probe behavior.

## 0.4.5 - 2026-12-20

- Added `Start-AntigravityWithCurrentProxy.ps1 -AsJson` for automation-friendly validation and launch output.
- JSON mode keeps stdout machine-readable and includes only non-secret proxy metadata, effective policy, and optional PID.

## 0.4.4 - 2026-12-20

- Added validated `ChromiumBypassList` configuration and CLI support while retaining the safe loopback default.
- The launcher rejects quote/newline injection in the Chromium bypass value and reports the effective non-secret policy in status output.

## 0.4.3 - 2026-12-20

- Expanded safe executable discovery to common `Antigravity IDE` variants and Windows App Paths registry entries.
- Registry-derived paths remain subject to the same absolute-path, filename, and existing-file checks as explicit paths.

## 0.4.2 - 2026-12-20

- Added a `netstat.exe` fallback for Windows environments where `Get-NetTCPConnection` is unavailable.
- Listener diagnostics now retain the listener count, addresses, owner PID, and owner process name to make discovery failures actionable.

## 0.4.1 - 2026-12-20

- Fixed `-AllowRemoteProxy` so an explicit remote endpoint must complete the selected HTTP or SOCKS5 handshake instead of being trusted solely because it is reachable as an address.
- Kept local process ownership checks for the default mode and preserved credential-free proxy URL handling.

## 0.4.0 - 2026-12-20

- Added versioned launcher configuration with `SchemaVersion: 1` and explicit rejection of unsupported schemas.
- Existing configurations without the field remain compatible and continue to use schema version 1 defaults.

## 0.3.10 - 2026-12-20

- Added `scripts/Test-Release.ps1` to run the regression suite, syntax-safe diff checks, semantic version validation, and release-manifest validation as one gate.
- The gate can optionally write a manifest outside the repository without adding generated release files to source control.

## 0.3.9 - 2026-12-20

- Added deterministic local HTTP CONNECT and SOCKS5 protocol fixtures to the regression suite.
- Protocol tests now cover successful handshakes without requiring Antigravity or a user proxy to be installed in CI.

## 0.3.8 - 2026-12-20

- Added bounded `ProxyTimeoutMilliseconds` configuration and CLI support for listener/protocol validation.
- Status diagnostics now report the effective timeout, and the example configuration documents the new field.

## 0.3.7 - 2026-12-20

- Added `-ArgumentsJson` for a safe public JSON-array argument interface that avoids PowerShell array/position binding surprises.
- Rejects malformed JSON and non-string argument items before starting Antigravity.

## 0.3.6 - 2026-12-20

- Made `Get-AntigravityProxyStatus.ps1` load the same local configuration as the launcher, with explicit CLI values taking precedence.
- Added safe configuration status fields and invalid-config reporting without exposing proxy credentials.

## 0.3.5 - 2026-12-20

- Added `Get-ProxyListenerValidation` with structured reason, owner, protocol, and port fields for troubleshooting.
- Kept `Test-ProxyListener` as a boolean compatibility wrapper over the detailed result.

## 0.3.4 - 2026-12-20

- Honored the Windows Internet Settings `ProxyEnable` flag instead of probing a disabled registry proxy.
- Accepted common `socks=`, `socks5=`, and `socks5h=` proxy mappings while retaining credential-free URL validation.

## 0.3.3 - 2026-12-20

- Added fallback discovery for loopback listeners owned by a recognized proxy process when a runtime YAML is unavailable.
- Fallback candidates remain subject to the existing listener ownership and active protocol handshake checks.

## 0.3.2 - 2026-12-20

- Normalized `localhost` matching case-insensitively and handled bracketed IPv6 loopback consistently.
- Rejected proxy ports outside the valid TCP range before listener or protocol checks.

## 0.3.1 - 2026-12-20

- Made `Start-AntigravityWithCurrentProxy.ps1 -ValidateOnly` independent of Antigravity installation and process state.
- Explicit app paths remain validated when supplied, while ordinary proxy-only checks no longer fail because the app is already running.

## 0.2.10 - 2026-12-20

- Added reproducible SHA-256 release manifest generation.
- Added the ten-version enhancement-series release checklist and final regression coverage.

## 0.2.9 - 2026-12-20

- Added machine-readable `diagnose.ps1 -AsJson` output.
- Redacted persistent proxy variable values from normal diagnostics; only presence is reported.

## 0.2.8 - 2026-12-20

- Hardened proxy URL validation by rejecting paths, queries, fragments, and non-loopback auto targets.
- Corrected IPv6 loopback (`[::1]`) recognition and protocol probe routing.

## 0.2.7 - 2026-12-20

- Added a Windows GitHub Actions workflow for PowerShell syntax and safe launcher regression tests.
- Tests no longer require Antigravity or a live proxy to be installed on the runner; live checks remain informational when unavailable.

## 0.2.6 - 2026-12-20

- Added `Get-AntigravityProxyStatus.ps1` for safe human-readable or JSON diagnostics.
- Status output reports only whether persistent proxy variables exist, never their values.

## 0.2.5 - 2026-12-20

- Added Windows command-line quoting helpers for arguments containing spaces, quotes, or trailing backslashes.
- Added an internal `ArgumentList` path while retaining the public raw `Arguments` compatibility path.

## 0.2.4 - 2026-12-20

- Added Chromium/Electron `--proxy-server` and loopback `--proxy-bypass-list` flags by default.
- Added `-NoChromiumProxy` and `UseChromiumProxy` configuration for compatibility fallback.

## 0.2.3 - 2026-12-20

- Added active HTTP CONNECT and SOCKS5 no-auth handshakes after TCP/process validation.
- Refused proxy listeners that are open but not usable for the selected protocol.

## 0.2.2 - 2026-12-20

- Added optional, strictly validated `launcher.local.json` configuration.
- Added `launcher.example.json`; local configuration is ignored and never committed.
- CLI parameters remain higher priority than configuration values.

## 0.2.1 - 2026-12-20

- Added safe Antigravity executable discovery across common user, Program Files, and x86 installation paths.
- Explicit `-AppPath` values must be absolute and end in `Antigravity.exe`.

## 0.2.0 - 2026-12-20

- Connected the local working tree to the upstream GitHub repository.
- Added dynamic local proxy discovery with listener and process-owner validation.
- Injected proxy variables directly into the Antigravity child process without changing persistent system or user settings.
- Added diagnostics, tests, and an optional standalone desktop shortcut.

## 0.3.0 - 2026-12-20

- Published the two-series maintenance roadmap for the downstream enhancement fork.
- Documented the upstream review baseline and the 20-version verification policy.
## 0.5.0 - 2026-12-20

- Opened the second downstream maintenance round covering protocol correctness, discovery evidence, and operational hardening.
- Recorded the v0.5/v0.6 scope and compatibility policy after the latest upstream fetch.
## 0.6.0 - 2026-12-20

- Opened the operational-hardening series for bounded input, deterministic diagnostics, shortcut dry runs, and release verification.

## 2.0.2 - 2026-12-20

- Added a reusable three-part semantic-version predicate.

## 2.0.3 - 2026-12-20

- Added deterministic configuration field inventory.

## 2.0.4 - 2026-12-20

- Added an explicit configuration field-set validator.

## 2.0.5 - 2026-12-20

- Added culture-independent bounded integer conversion.

## 2.0.6 - 2026-12-20

- Added canonical boolean text conversion.

## 2.0.7 - 2026-12-20

- Added a safe loopback endpoint predicate.

## 2.0.8 - 2026-12-20

- Added canonical proxy endpoint text.

## 2.0.9 - 2026-12-20

- Added a secret-free configuration summary.

## 2.0.10 - 2026-12-20

- Closed the v2 configuration-contract series with an example contract.

## 3.0.1 - 2026-12-20

- Added a structured HTTP proxy status-line parser.

## 3.0.2 - 2026-12-20

- Added a structured SOCKS5 method-reply parser.

## 3.0.3 - 2026-12-20

- Added stable protocol failure categorization.

## 3.0.4 - 2026-12-20

- Added deterministic TLS server-name normalization.

## 3.0.5 - 2026-12-20

- Added IPv4/IPv6 listener address parsing.

## 3.0.6 - 2026-12-20

- Added a strict listener PID predicate.

## 3.0.7 - 2026-12-20

- Added a canonical candidate identity key.

## 3.0.8 - 2026-12-20

- Added deterministic proxy candidate ordering.

## 3.0.9 - 2026-12-20

- Added bounded discovery-limit validation.

## 3.0.10 - 2026-12-20

- Closed the v3 protocol and discovery series with an outcome summary.

## 4.0.1 - 2026-12-20

- Added an explicit child-process environment map.

## 4.0.2 - 2026-12-20

- Added a safe environment-map isolation contract.

## 4.0.3 - 2026-12-20

- Added a stable argument-vector conversion helper.

## 4.0.4 - 2026-12-20

- Added a strict argument-vector validator.

## 4.0.5 - 2026-12-20

- Added deterministic shortcut backup sequencing.

## 4.0.6 - 2026-12-20

- Added shortcut filename safety validation.

## 4.0.7 - 2026-12-20

- Added explicit launcher mode reporting.

## 4.0.8 - 2026-12-20

- Added safe launcher result summarization.

## 4.0.9 - 2026-12-20

- Added a stable WhatIf action contract.

## 4.0.10 - 2026-12-20

- Closed the v4 launcher and process-safety series.

## 5.0.1 - 2026-12-20

- Added explicit status health-scope metadata.

## 5.0.2 - 2026-12-20

- Added status boolean normalization.

## 5.0.3 - 2026-12-20

- Added secret-free endpoint metadata.

## 5.0.4 - 2026-12-20

- Added structured proxy identity metadata.

## 5.0.5 - 2026-12-20

- Added stable discovery summary metadata.

## 5.0.6 - 2026-12-20

- Added deterministic NO_PROXY summary metadata.

## 5.0.7 - 2026-12-20

- Added invariant UTC timestamp serialization.

## 5.0.8 - 2026-12-20

- Added compact status summary projection.

## 5.0.9 - 2026-12-20

- Added deterministic top-level JSON shape fingerprints.

## 5.0.10 - 2026-12-20

- Closed the v5 status and observability series.

## 6.0.1 - 2026-12-20

- Added a manifest relative-path predicate.

## 6.0.2 - 2026-12-20

- Added culture-independent ordinal path keys.

## 6.0.3 - 2026-12-20

- Added a canonical manifest record formatter.

## 6.0.4 - 2026-12-20

- Added explicit generated-manifest timestamp validation.

## 6.0.5 - 2026-12-20

- Added annotated-tag subject validation.

## 6.0.6 - 2026-12-20

- Added tag-to-HEAD alignment validation.

## 6.0.7 - 2026-12-20

- Added a release metadata summary projection.

## 6.0.8 - 2026-12-20

- Added normalized artifact hash records.

## 6.0.9 - 2026-12-20

- Added clean-tree text validation.

## 6.0.10 - 2026-12-20

- Closed the v6 manifest and release-integrity series.

## 7.0.1 - 2026-12-20

- Added required workflow-job detection.

## 7.0.2 - 2026-12-20

- Added workflow permission policy matching.

## 7.0.3 - 2026-12-20

- Added workflow timeout policy matching.

## 7.0.4 - 2026-12-20

- Added workflow concurrency policy matching.

## 7.0.5 - 2026-12-20

- Added checkout history-depth validation.

## 7.0.6 - 2026-12-20

- Added explicit workflow shell validation.

## 7.0.7 - 2026-12-20

- Added unsafe workflow-trigger detection.

## 7.0.8 - 2026-12-20

- Added a bounded workflow text check.

## 7.0.9 - 2026-12-20

- Added hosted-run job summary projection.

## 7.0.10 - 2026-12-20

- Closed the v7 GitHub Actions policy series.

## 8.0.1 - 2026-12-20

- Added remote URL classification.

## 8.0.2 - 2026-12-20

- Added a repository divergence summary.

## 8.0.3 - 2026-12-20

- Added tag inventory summary metadata.

## 8.0.4 - 2026-12-20

- Added clean-tree summary metadata.

## 8.0.5 - 2026-12-20

- Added an upstream fetch receipt projection.

## 8.0.6 - 2026-12-20

- Added fork/upstream publication separation validation.

## 8.0.7 - 2026-12-20

- Added bounded repository file inventory.

## 8.0.8 - 2026-12-20

- Added repository health JSON shape extraction.

## 8.0.9 - 2026-12-20

- Added a compact maintenance report projection.

## 8.0.10 - 2026-12-20

- Closed the v8 repository provenance series.

## 9.0.1 - 2026-12-20

- Added PowerShell edition reporting.

## 9.0.2 - 2026-12-20

- Added parser diagnostic status validation.

## 9.0.3 - 2026-12-20

- Added a culture-independent key helper.

## 9.0.4 - 2026-12-20

- Added deterministic LF line-ending normalization.

## 9.0.5 - 2026-12-20

- Added safe repository-relative path conversion.

## 9.0.6 - 2026-12-20

- Added invariant UTF-8 byte conversion.

## 9.0.7 - 2026-12-20

- Added optional command availability checks.

## 9.0.8 - 2026-12-20

- Added CI checkout compatibility validation.

## 9.0.9 - 2026-12-20

- Added a normalized cross-host JSON shape key.

## 9.0.10 - 2026-12-20

- Closed the v9 portability and compatibility series.

## 10.0.1 - 2026-12-20

- Added README command coverage summary.

## 10.0.2 - 2026-12-20

- Added example configuration summary.

## 10.0.3 - 2026-12-20

- Added an error-code troubleshooting step lookup.

## 10.0.4 - 2026-12-20

- Added a safe error-code reference map.

## 10.0.5 - 2026-12-20

- Added a release verification guide summary.

## 10.0.6 - 2026-12-20

- Added explicit non-destructive rollback guidance.

## 10.0.7 - 2026-12-20

- Added required-token documentation parity checking.

## 10.0.8 - 2026-12-20

- Added a credential-free structured output example.

## 10.0.9 - 2026-12-20

- Added a focused documentation contract predicate.

## 10.0.10 - 2026-12-20

- Closed the v10 documentation and ergonomics series.

## 11.0.1 - 2026-12-20

- Added an offline end-to-end flow contract.

## 11.0.2 - 2026-12-20

- Added a read/probe/validate live-safe boundary.

## 11.0.3 - 2026-12-20

- Added final JSON schema inventory projection.

## 11.0.4 - 2026-12-20

- Added final manifest inventory projection.

## 11.0.5 - 2026-12-20

- Added final workflow policy inventory.

## 11.0.6 - 2026-12-20

- Added final repository provenance inventory.

## 11.0.7 - 2026-12-20

- Added a reproducibility receipt projection.

## 11.0.8 - 2026-12-20

- Added final artifact hash receipt validation.

## 11.0.9 - 2026-12-20

- Added a final dual-host gate predicate.

## 11.0.10 - 2026-12-20

- Closed the v11 final integration and delivery series.

## 11.0.11 - 2026-12-20

- Fix IPv6 proxy protocol probes to connect to the URI's actual DnsSafeHost instead of forcing every IPv6 candidate to ::1.
- Add cross-host regression coverage for remote IPv6 and localhost proxy connect-host normalization.

## 12.0.0 - 2026-12-21

- Opened the v12-v31 maintenance program and recorded the 200-increment plan.

## 12.0.1 - 2026-12-21

- Added presence coverage for configuration schema and safe defaults.

## 12.0.2 - 2026-12-21

- Added summary coverage for configuration schema and safe defaults.

## 12.0.3 - 2026-12-21

- Added canonical coverage for configuration schema and safe defaults.

## 12.0.4 - 2026-12-21

- Added count coverage for configuration schema and safe defaults.

## 12.0.5 - 2026-12-21

- Added shape coverage for configuration schema and safe defaults.

## 12.0.6 - 2026-12-21

- Added bounded coverage for configuration schema and safe defaults.

## 12.0.7 - 2026-12-21

- Added safe coverage for configuration schema and safe defaults.

## 12.0.8 - 2026-12-21

- Added label coverage for configuration schema and safe defaults.

## 12.0.9 - 2026-12-21

- Added fingerprint coverage for configuration schema and safe defaults.

## 12.0.10 - 2026-12-21

- Added contract coverage for configuration schema and safe defaults.

## 13.0.1 - 2026-12-21

- Added presence coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.2 - 2026-12-21

- Added summary coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.3 - 2026-12-21

- Added canonical coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.4 - 2026-12-21

- Added count coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.5 - 2026-12-21

- Added shape coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.6 - 2026-12-21

- Added bounded coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.7 - 2026-12-21

- Added safe coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.8 - 2026-12-21

- Added label coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.9 - 2026-12-21

- Added fingerprint coverage for proxy URI, authority, and IPv6 normalization.

## 13.0.10 - 2026-12-21

- Added contract coverage for proxy URI, authority, and IPv6 normalization.

## 14.0.1 - 2026-12-21

- Added presence coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.2 - 2026-12-21

- Added summary coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.3 - 2026-12-21

- Added canonical coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.4 - 2026-12-21

- Added count coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.5 - 2026-12-21

- Added shape coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.6 - 2026-12-21

- Added bounded coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.7 - 2026-12-21

- Added safe coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.8 - 2026-12-21

- Added label coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.9 - 2026-12-21

- Added fingerprint coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 14.0.10 - 2026-12-21

- Added contract coverage for HTTP, SOCKS5, TLS, and protocol result contracts.

## 15.0.1 - 2026-12-21

- Added presence coverage for candidate discovery, deduplication, and limits.

## 15.0.2 - 2026-12-21

- Added summary coverage for candidate discovery, deduplication, and limits.

## 15.0.3 - 2026-12-21

- Added canonical coverage for candidate discovery, deduplication, and limits.

## 15.0.4 - 2026-12-21

- Added count coverage for candidate discovery, deduplication, and limits.

## 15.0.5 - 2026-12-21

- Added shape coverage for candidate discovery, deduplication, and limits.

## 15.0.6 - 2026-12-21

- Added bounded coverage for candidate discovery, deduplication, and limits.

## 15.0.7 - 2026-12-21

- Added safe coverage for candidate discovery, deduplication, and limits.

## 15.0.8 - 2026-12-21

- Added label coverage for candidate discovery, deduplication, and limits.

## 15.0.9 - 2026-12-21

- Added fingerprint coverage for candidate discovery, deduplication, and limits.

## 15.0.10 - 2026-12-21

- Added contract coverage for candidate discovery, deduplication, and limits.

## 16.0.1 - 2026-12-21

- Added presence coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.2 - 2026-12-21

- Added summary coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.3 - 2026-12-21

- Added canonical coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.4 - 2026-12-21

- Added count coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.5 - 2026-12-21

- Added shape coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.6 - 2026-12-21

- Added bounded coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.7 - 2026-12-21

- Added safe coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.8 - 2026-12-21

- Added label coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.9 - 2026-12-21

- Added fingerprint coverage for launcher arguments, process isolation, and WhatIf behavior.

## 16.0.10 - 2026-12-21

- Added contract coverage for launcher arguments, process isolation, and WhatIf behavior.

## 17.0.1 - 2026-12-21

- Added presence coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.2 - 2026-12-21

- Added summary coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.3 - 2026-12-21

- Added canonical coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.4 - 2026-12-21

- Added count coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.5 - 2026-12-21

- Added shape coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.6 - 2026-12-21

- Added bounded coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.7 - 2026-12-21

- Added safe coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.8 - 2026-12-21

- Added label coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.9 - 2026-12-21

- Added fingerprint coverage for proxy environment and deterministic NO_PROXY handling.

## 17.0.10 - 2026-12-21

- Added contract coverage for proxy environment and deterministic NO_PROXY handling.

## 18.0.1 - 2026-12-21

- Added presence coverage for status, health scope, and diagnostic projections.

## 18.0.2 - 2026-12-21

- Added summary coverage for status, health scope, and diagnostic projections.

## 18.0.3 - 2026-12-21

- Added canonical coverage for status, health scope, and diagnostic projections.

## 18.0.4 - 2026-12-21

- Added count coverage for status, health scope, and diagnostic projections.

## 18.0.5 - 2026-12-21

- Added shape coverage for status, health scope, and diagnostic projections.

## 18.0.6 - 2026-12-21

- Added bounded coverage for status, health scope, and diagnostic projections.

## 18.0.7 - 2026-12-21

- Added safe coverage for status, health scope, and diagnostic projections.

## 18.0.8 - 2026-12-21

- Added label coverage for status, health scope, and diagnostic projections.

## 18.0.9 - 2026-12-21

- Added fingerprint coverage for status, health scope, and diagnostic projections.

## 18.0.10 - 2026-12-21

- Added contract coverage for status, health scope, and diagnostic projections.

## 19.0.1 - 2026-12-21

- Added presence coverage for deterministic release manifest and digest integrity.

## 19.0.2 - 2026-12-21

- Added summary coverage for deterministic release manifest and digest integrity.

## 19.0.3 - 2026-12-21

- Added canonical coverage for deterministic release manifest and digest integrity.

## 19.0.4 - 2026-12-21

- Added count coverage for deterministic release manifest and digest integrity.

## 19.0.5 - 2026-12-21

- Added shape coverage for deterministic release manifest and digest integrity.

## 19.0.6 - 2026-12-21

- Added bounded coverage for deterministic release manifest and digest integrity.

## 19.0.7 - 2026-12-21

- Added safe coverage for deterministic release manifest and digest integrity.

## 19.0.8 - 2026-12-21

- Added label coverage for deterministic release manifest and digest integrity.

## 19.0.9 - 2026-12-21

- Added fingerprint coverage for deterministic release manifest and digest integrity.

## 19.0.10 - 2026-12-21

- Added contract coverage for deterministic release manifest and digest integrity.

## 20.0.1 - 2026-12-21

- Added presence coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.2 - 2026-12-21

- Added summary coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.3 - 2026-12-21

- Added canonical coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.4 - 2026-12-21

- Added count coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.5 - 2026-12-21

- Added shape coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.6 - 2026-12-21

- Added bounded coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.7 - 2026-12-21

- Added safe coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.8 - 2026-12-21

- Added label coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.9 - 2026-12-21

- Added fingerprint coverage for release metadata, tag alignment, and evidence receipts.

## 20.0.10 - 2026-12-21

- Added contract coverage for release metadata, tag alignment, and evidence receipts.

## 21.0.1 - 2026-12-21

- Added presence coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.2 - 2026-12-21

- Added summary coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.3 - 2026-12-21

- Added canonical coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.4 - 2026-12-21

- Added count coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.5 - 2026-12-21

- Added shape coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.6 - 2026-12-21

- Added bounded coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.7 - 2026-12-21

- Added safe coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.8 - 2026-12-21

- Added label coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.9 - 2026-12-21

- Added fingerprint coverage for GitHub Actions policy, job graph, and read-only execution.

## 21.0.10 - 2026-12-21

- Added contract coverage for GitHub Actions policy, job graph, and read-only execution.

## 22.0.1 - 2026-12-21

- Added presence coverage for repository provenance, remotes, and upstream divergence.

## 22.0.2 - 2026-12-21

- Added summary coverage for repository provenance, remotes, and upstream divergence.

## 22.0.3 - 2026-12-21

- Added canonical coverage for repository provenance, remotes, and upstream divergence.

## 22.0.4 - 2026-12-21

- Added count coverage for repository provenance, remotes, and upstream divergence.

## 22.0.5 - 2026-12-21

- Added shape coverage for repository provenance, remotes, and upstream divergence.

## 22.0.6 - 2026-12-21

- Added bounded coverage for repository provenance, remotes, and upstream divergence.

## 22.0.7 - 2026-12-21

- Added safe coverage for repository provenance, remotes, and upstream divergence.

## 22.0.8 - 2026-12-21

- Added label coverage for repository provenance, remotes, and upstream divergence.

## 22.0.9 - 2026-12-21

- Added fingerprint coverage for repository provenance, remotes, and upstream divergence.

## 22.0.10 - 2026-12-21

- Added contract coverage for repository provenance, remotes, and upstream divergence.

## 23.0.1 - 2026-12-21

- Added presence coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.2 - 2026-12-21

- Added summary coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.3 - 2026-12-21

- Added canonical coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.4 - 2026-12-21

- Added count coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.5 - 2026-12-21

- Added shape coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.6 - 2026-12-21

- Added bounded coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.7 - 2026-12-21

- Added safe coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.8 - 2026-12-21

- Added label coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.9 - 2026-12-21

- Added fingerprint coverage for README, troubleshooting, verification, and rollback documentation.

## 23.0.10 - 2026-12-21

- Added contract coverage for README, troubleshooting, verification, and rollback documentation.

## 24.0.1 - 2026-12-21

- Added presence coverage for bounded filesystem access and path confinement.

## 24.0.2 - 2026-12-21

- Added summary coverage for bounded filesystem access and path confinement.

## 24.0.3 - 2026-12-21

- Added canonical coverage for bounded filesystem access and path confinement.

## 24.0.4 - 2026-12-21

- Added count coverage for bounded filesystem access and path confinement.

## 24.0.5 - 2026-12-21

- Added shape coverage for bounded filesystem access and path confinement.

## 24.0.6 - 2026-12-21

- Added bounded coverage for bounded filesystem access and path confinement.

## 24.0.7 - 2026-12-21

- Added safe coverage for bounded filesystem access and path confinement.

## 24.0.8 - 2026-12-21

- Added label coverage for bounded filesystem access and path confinement.

## 24.0.9 - 2026-12-21

- Added fingerprint coverage for bounded filesystem access and path confinement.

## 24.0.10 - 2026-12-21

- Added contract coverage for bounded filesystem access and path confinement.

## 25.0.1 - 2026-12-21

- Added presence coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.2 - 2026-12-21

- Added summary coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.3 - 2026-12-21

- Added canonical coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.4 - 2026-12-21

- Added count coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.5 - 2026-12-21

- Added shape coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.6 - 2026-12-21

- Added bounded coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.7 - 2026-12-21

- Added safe coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.8 - 2026-12-21

- Added label coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.9 - 2026-12-21

- Added fingerprint coverage for cross-host JSON shape, null, array, and canonical ordering.

## 25.0.10 - 2026-12-21

- Added contract coverage for cross-host JSON shape, null, array, and canonical ordering.

## 26.0.1 - 2026-12-21

- Added presence coverage for stable error codes, contexts, and redaction.

## 26.0.2 - 2026-12-21

- Added summary coverage for stable error codes, contexts, and redaction.

## 26.0.3 - 2026-12-21

- Added canonical coverage for stable error codes, contexts, and redaction.

## 26.0.4 - 2026-12-21

- Added count coverage for stable error codes, contexts, and redaction.

## 26.0.5 - 2026-12-21

- Added shape coverage for stable error codes, contexts, and redaction.

## 26.0.6 - 2026-12-21

- Added bounded coverage for stable error codes, contexts, and redaction.

## 26.0.7 - 2026-12-21

- Added safe coverage for stable error codes, contexts, and redaction.

## 26.0.8 - 2026-12-21

- Added label coverage for stable error codes, contexts, and redaction.

## 26.0.9 - 2026-12-21

- Added fingerprint coverage for stable error codes, contexts, and redaction.

## 26.0.10 - 2026-12-21

- Added contract coverage for stable error codes, contexts, and redaction.

## 27.0.1 - 2026-12-21

- Added presence coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.2 - 2026-12-21

- Added summary coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.3 - 2026-12-21

- Added canonical coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.4 - 2026-12-21

- Added count coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.5 - 2026-12-21

- Added shape coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.6 - 2026-12-21

- Added bounded coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.7 - 2026-12-21

- Added safe coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.8 - 2026-12-21

- Added label coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.9 - 2026-12-21

- Added fingerprint coverage for security boundaries, credential safety, and unsafe input rejection.

## 27.0.10 - 2026-12-21

- Added contract coverage for security boundaries, credential safety, and unsafe input rejection.

## 28.0.1 - 2026-12-21

- Added presence coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.2 - 2026-12-21

- Added summary coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.3 - 2026-12-21

- Added canonical coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.4 - 2026-12-21

- Added count coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.5 - 2026-12-21

- Added shape coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.6 - 2026-12-21

- Added bounded coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.7 - 2026-12-21

- Added safe coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.8 - 2026-12-21

- Added label coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.9 - 2026-12-21

- Added fingerprint coverage for bounded work, timeouts, output sizes, and scan budgets.

## 28.0.10 - 2026-12-21

- Added contract coverage for bounded work, timeouts, output sizes, and scan budgets.

## 29.0.1 - 2026-12-21

- Added presence coverage for cross-command integration and schema consistency.

## 29.0.2 - 2026-12-21

- Added summary coverage for cross-command integration and schema consistency.

## 29.0.3 - 2026-12-21

- Added canonical coverage for cross-command integration and schema consistency.

## 29.0.4 - 2026-12-21

- Added count coverage for cross-command integration and schema consistency.

## 29.0.5 - 2026-12-21

- Added shape coverage for cross-command integration and schema consistency.

## 29.0.6 - 2026-12-21

- Added bounded coverage for cross-command integration and schema consistency.

## 29.0.7 - 2026-12-21

- Added safe coverage for cross-command integration and schema consistency.

## 29.0.8 - 2026-12-21

- Added label coverage for cross-command integration and schema consistency.

## 29.0.9 - 2026-12-21

- Added fingerprint coverage for cross-command integration and schema consistency.

## 29.0.10 - 2026-12-21

- Added contract coverage for cross-command integration and schema consistency.

## 30.0.1 - 2026-12-21

- Added presence coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.2 - 2026-12-21

- Added summary coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.3 - 2026-12-21

- Added canonical coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.4 - 2026-12-21

- Added count coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.5 - 2026-12-21

- Added shape coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.6 - 2026-12-21

- Added bounded coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.7 - 2026-12-21

- Added safe coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.8 - 2026-12-21

- Added label coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.9 - 2026-12-21

- Added fingerprint coverage for maintenance-run receipts, dual-host checks, and operability.

## 30.0.10 - 2026-12-21

- Added contract coverage for maintenance-run receipts, dual-host checks, and operability.

## 31.0.1 - 2026-12-21

- Added presence coverage for final reproducibility, delivery, and release integration.

## 31.0.2 - 2026-12-21

- Added summary coverage for final reproducibility, delivery, and release integration.

## 31.0.3 - 2026-12-21

- Added canonical coverage for final reproducibility, delivery, and release integration.

## 31.0.4 - 2026-12-21

- Added count coverage for final reproducibility, delivery, and release integration.

## 31.0.5 - 2026-12-21

- Added shape coverage for final reproducibility, delivery, and release integration.

## 31.0.6 - 2026-12-21

- Added bounded coverage for final reproducibility, delivery, and release integration.

## 31.0.7 - 2026-12-21

- Added safe coverage for final reproducibility, delivery, and release integration.

## 31.0.8 - 2026-12-21

- Added label coverage for final reproducibility, delivery, and release integration.

## 31.0.9 - 2026-12-21

- Added fingerprint coverage for final reproducibility, delivery, and release integration.

## 31.0.10 - 2026-12-21

- Added contract coverage for final reproducibility, delivery, and release integration.

## 32.0.1 - 2026-12-21

- Added presence coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.2 - 2026-12-21

- Added summary coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.3 - 2026-12-21

- Added canonical coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.4 - 2026-12-21

- Added count coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.5 - 2026-12-21

- Added shape coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.6 - 2026-12-21

- Added bounded coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.7 - 2026-12-21

- Added safe coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.8 - 2026-12-21

- Added label coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.9 - 2026-12-21

- Added fingerprint coverage for HTTP proxy authentication fixtures and rejection handling.

## 32.0.10 - 2026-12-21

- Added contract coverage for HTTP proxy authentication fixtures and rejection handling.

## 33.0.1 - 2026-12-21

- Added presence coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.2 - 2026-12-21

- Added summary coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.3 - 2026-12-21

- Added canonical coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.4 - 2026-12-21

- Added count coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.5 - 2026-12-21

- Added shape coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.6 - 2026-12-21

- Added bounded coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.7 - 2026-12-21

- Added safe coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.8 - 2026-12-21

- Added label coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.9 - 2026-12-21

- Added fingerprint coverage for SOCKS5 method negotiation and authentication fixtures.

## 33.0.10 - 2026-12-21

- Added contract coverage for SOCKS5 method negotiation and authentication fixtures.

## 34.0.1 - 2026-12-21

- Added presence coverage for TLS server names and certificate diagnostics.

## 34.0.2 - 2026-12-21

- Added summary coverage for TLS server names and certificate diagnostics.

## 34.0.3 - 2026-12-21

- Added canonical coverage for TLS server names and certificate diagnostics.

## 34.0.4 - 2026-12-21

- Added count coverage for TLS server names and certificate diagnostics.

## 34.0.5 - 2026-12-21

- Added shape coverage for TLS server names and certificate diagnostics.

## 34.0.6 - 2026-12-21

- Added bounded coverage for TLS server names and certificate diagnostics.

## 34.0.7 - 2026-12-21

- Added safe coverage for TLS server names and certificate diagnostics.

## 34.0.8 - 2026-12-21

- Added label coverage for TLS server names and certificate diagnostics.

## 34.0.9 - 2026-12-21

- Added fingerprint coverage for TLS server names and certificate diagnostics.

## 34.0.10 - 2026-12-21

- Added contract coverage for TLS server names and certificate diagnostics.

## 35.0.1 - 2026-12-21

- Added presence coverage for IPv6 authority parsing and address canonicalization.

## 35.0.2 - 2026-12-21

- Added summary coverage for IPv6 authority parsing and address canonicalization.

## 35.0.3 - 2026-12-21

- Added canonical coverage for IPv6 authority parsing and address canonicalization.

## 35.0.4 - 2026-12-21

- Added count coverage for IPv6 authority parsing and address canonicalization.

## 35.0.5 - 2026-12-21

- Added shape coverage for IPv6 authority parsing and address canonicalization.

## 35.0.6 - 2026-12-21

- Added bounded coverage for IPv6 authority parsing and address canonicalization.

## 35.0.7 - 2026-12-21

- Added safe coverage for IPv6 authority parsing and address canonicalization.

## 35.0.8 - 2026-12-21

- Added label coverage for IPv6 authority parsing and address canonicalization.

## 35.0.9 - 2026-12-21

- Added fingerprint coverage for IPv6 authority parsing and address canonicalization.

## 35.0.10 - 2026-12-21

- Added contract coverage for IPv6 authority parsing and address canonicalization.

## 36.0.1 - 2026-12-21

- Added presence coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.2 - 2026-12-21

- Added summary coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.3 - 2026-12-21

- Added canonical coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.4 - 2026-12-21

- Added count coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.5 - 2026-12-21

- Added shape coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.6 - 2026-12-21

- Added bounded coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.7 - 2026-12-21

- Added safe coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.8 - 2026-12-21

- Added label coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.9 - 2026-12-21

- Added fingerprint coverage for HTTP status parsing and protocol error taxonomy.

## 36.0.10 - 2026-12-21

- Added contract coverage for HTTP status parsing and protocol error taxonomy.

## 37.0.1 - 2026-12-21

- Added presence coverage for discovery source ordering and deterministic deduplication.

## 37.0.2 - 2026-12-21

- Added summary coverage for discovery source ordering and deterministic deduplication.

## 37.0.3 - 2026-12-21

- Added canonical coverage for discovery source ordering and deterministic deduplication.

## 37.0.4 - 2026-12-21

- Added count coverage for discovery source ordering and deterministic deduplication.

## 37.0.5 - 2026-12-21

- Added shape coverage for discovery source ordering and deterministic deduplication.

## 37.0.6 - 2026-12-21

- Added bounded coverage for discovery source ordering and deterministic deduplication.

## 37.0.7 - 2026-12-21

- Added safe coverage for discovery source ordering and deterministic deduplication.

## 37.0.8 - 2026-12-21

- Added label coverage for discovery source ordering and deterministic deduplication.

## 37.0.9 - 2026-12-21

- Added fingerprint coverage for discovery source ordering and deterministic deduplication.

## 37.0.10 - 2026-12-21

- Added contract coverage for discovery source ordering and deterministic deduplication.

## 38.0.1 - 2026-12-21

- Added presence coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.2 - 2026-12-21

- Added summary coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.3 - 2026-12-21

- Added canonical coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.4 - 2026-12-21

- Added count coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.5 - 2026-12-21

- Added shape coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.6 - 2026-12-21

- Added bounded coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.7 - 2026-12-21

- Added safe coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.8 - 2026-12-21

- Added label coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.9 - 2026-12-21

- Added fingerprint coverage for listener lifecycle, PID validation, and stale process handling.

## 38.0.10 - 2026-12-21

- Added contract coverage for listener lifecycle, PID validation, and stale process handling.

## 39.0.1 - 2026-12-21

- Added presence coverage for child process isolation and environment ownership.

## 39.0.2 - 2026-12-21

- Added summary coverage for child process isolation and environment ownership.

## 39.0.3 - 2026-12-21

- Added canonical coverage for child process isolation and environment ownership.

## 39.0.4 - 2026-12-21

- Added count coverage for child process isolation and environment ownership.

## 39.0.5 - 2026-12-21

- Added shape coverage for child process isolation and environment ownership.

## 39.0.6 - 2026-12-21

- Added bounded coverage for child process isolation and environment ownership.

## 39.0.7 - 2026-12-21

- Added safe coverage for child process isolation and environment ownership.

## 39.0.8 - 2026-12-21

- Added label coverage for child process isolation and environment ownership.

## 39.0.9 - 2026-12-21

- Added fingerprint coverage for child process isolation and environment ownership.

## 39.0.10 - 2026-12-21

- Added contract coverage for child process isolation and environment ownership.

## 40.0.1 - 2026-12-21

- Added presence coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.2 - 2026-12-21

- Added summary coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.3 - 2026-12-21

- Added canonical coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.4 - 2026-12-21

- Added count coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.5 - 2026-12-21

- Added shape coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.6 - 2026-12-21

- Added bounded coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.7 - 2026-12-21

- Added safe coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.8 - 2026-12-21

- Added label coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.9 - 2026-12-21

- Added fingerprint coverage for NO_PROXY token parsing and loopback preservation.

## 40.0.10 - 2026-12-21

- Added contract coverage for NO_PROXY token parsing and loopback preservation.

## 41.0.1 - 2026-12-21

- Added presence coverage for launch mode selection and validation-only behavior.

## 41.0.2 - 2026-12-21

- Added summary coverage for launch mode selection and validation-only behavior.

## 41.0.3 - 2026-12-21

- Added canonical coverage for launch mode selection and validation-only behavior.

## 41.0.4 - 2026-12-21

- Added count coverage for launch mode selection and validation-only behavior.

## 41.0.5 - 2026-12-21

- Added shape coverage for launch mode selection and validation-only behavior.

## 41.0.6 - 2026-12-21

- Added bounded coverage for launch mode selection and validation-only behavior.

## 41.0.7 - 2026-12-21

- Added safe coverage for launch mode selection and validation-only behavior.

## 41.0.8 - 2026-12-21

- Added label coverage for launch mode selection and validation-only behavior.

## 41.0.9 - 2026-12-21

- Added fingerprint coverage for launch mode selection and validation-only behavior.

## 41.0.10 - 2026-12-21

- Added contract coverage for launch mode selection and validation-only behavior.

## 42.0.1 - 2026-12-21

- Added presence coverage for health result schema and scope semantics.

## 42.0.2 - 2026-12-21

- Added summary coverage for health result schema and scope semantics.

## 42.0.3 - 2026-12-21

- Added canonical coverage for health result schema and scope semantics.

## 42.0.4 - 2026-12-21

- Added count coverage for health result schema and scope semantics.

## 42.0.5 - 2026-12-21

- Added shape coverage for health result schema and scope semantics.

## 42.0.6 - 2026-12-21

- Added bounded coverage for health result schema and scope semantics.

## 42.0.7 - 2026-12-21

- Added safe coverage for health result schema and scope semantics.

## 42.0.8 - 2026-12-21

- Added label coverage for health result schema and scope semantics.

## 42.0.9 - 2026-12-21

- Added fingerprint coverage for health result schema and scope semantics.

## 42.0.10 - 2026-12-21

- Added contract coverage for health result schema and scope semantics.

## 43.0.1 - 2026-12-21

- Added presence coverage for diagnostic output safety and secret redaction.

## 43.0.2 - 2026-12-21

- Added summary coverage for diagnostic output safety and secret redaction.

## 43.0.3 - 2026-12-21

- Added canonical coverage for diagnostic output safety and secret redaction.

## 43.0.4 - 2026-12-21

- Added count coverage for diagnostic output safety and secret redaction.

## 43.0.5 - 2026-12-21

- Added shape coverage for diagnostic output safety and secret redaction.

## 43.0.6 - 2026-12-21

- Added bounded coverage for diagnostic output safety and secret redaction.

## 43.0.7 - 2026-12-21

- Added safe coverage for diagnostic output safety and secret redaction.

## 43.0.8 - 2026-12-21

- Added label coverage for diagnostic output safety and secret redaction.

## 43.0.9 - 2026-12-21

- Added fingerprint coverage for diagnostic output safety and secret redaction.

## 43.0.10 - 2026-12-21

- Added contract coverage for diagnostic output safety and secret redaction.

## 44.0.1 - 2026-12-21

- Added presence coverage for configuration migration and compatibility markers.

## 44.0.2 - 2026-12-21

- Added summary coverage for configuration migration and compatibility markers.

## 44.0.3 - 2026-12-21

- Added canonical coverage for configuration migration and compatibility markers.

## 44.0.4 - 2026-12-21

- Added count coverage for configuration migration and compatibility markers.

## 44.0.5 - 2026-12-21

- Added shape coverage for configuration migration and compatibility markers.

## 44.0.6 - 2026-12-21

- Added bounded coverage for configuration migration and compatibility markers.

## 44.0.7 - 2026-12-21

- Added safe coverage for configuration migration and compatibility markers.

## 44.0.8 - 2026-12-21

- Added label coverage for configuration migration and compatibility markers.

## 44.0.9 - 2026-12-21

- Added fingerprint coverage for configuration migration and compatibility markers.

## 44.0.10 - 2026-12-21

- Added contract coverage for configuration migration and compatibility markers.

## 45.0.1 - 2026-12-21

- Added presence coverage for configuration defaults and safe fallback values.

## 45.0.2 - 2026-12-21

- Added summary coverage for configuration defaults and safe fallback values.

## 45.0.3 - 2026-12-21

- Added canonical coverage for configuration defaults and safe fallback values.

## 45.0.4 - 2026-12-21

- Added count coverage for configuration defaults and safe fallback values.

## 45.0.5 - 2026-12-21

- Added shape coverage for configuration defaults and safe fallback values.

## 45.0.6 - 2026-12-21

- Added bounded coverage for configuration defaults and safe fallback values.

## 45.0.7 - 2026-12-21

- Added safe coverage for configuration defaults and safe fallback values.

## 45.0.8 - 2026-12-21

- Added label coverage for configuration defaults and safe fallback values.

## 45.0.9 - 2026-12-21

- Added fingerprint coverage for configuration defaults and safe fallback values.

## 45.0.10 - 2026-12-21

- Added contract coverage for configuration defaults and safe fallback values.

## 46.0.1 - 2026-12-21

- Added presence coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.2 - 2026-12-21

- Added summary coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.3 - 2026-12-21

- Added canonical coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.4 - 2026-12-21

- Added count coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.5 - 2026-12-21

- Added shape coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.6 - 2026-12-21

- Added bounded coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.7 - 2026-12-21

- Added safe coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.8 - 2026-12-21

- Added label coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.9 - 2026-12-21

- Added fingerprint coverage for CLI argument quoting and argument-vector fidelity.

## 46.0.10 - 2026-12-21

- Added contract coverage for CLI argument quoting and argument-vector fidelity.

## 47.0.1 - 2026-12-21

- Added presence coverage for shortcut backup naming and collision avoidance.

## 47.0.2 - 2026-12-21

- Added summary coverage for shortcut backup naming and collision avoidance.

## 47.0.3 - 2026-12-21

- Added canonical coverage for shortcut backup naming and collision avoidance.

## 47.0.4 - 2026-12-21

- Added count coverage for shortcut backup naming and collision avoidance.

## 47.0.5 - 2026-12-21

- Added shape coverage for shortcut backup naming and collision avoidance.

## 47.0.6 - 2026-12-21

- Added bounded coverage for shortcut backup naming and collision avoidance.

## 47.0.7 - 2026-12-21

- Added safe coverage for shortcut backup naming and collision avoidance.

## 47.0.8 - 2026-12-21

- Added label coverage for shortcut backup naming and collision avoidance.

## 47.0.9 - 2026-12-21

- Added fingerprint coverage for shortcut backup naming and collision avoidance.

## 47.0.10 - 2026-12-21

- Added contract coverage for shortcut backup naming and collision avoidance.

## 48.0.1 - 2026-12-21

- Added presence coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.2 - 2026-12-21

- Added summary coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.3 - 2026-12-21

- Added canonical coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.4 - 2026-12-21

- Added count coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.5 - 2026-12-21

- Added shape coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.6 - 2026-12-21

- Added bounded coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.7 - 2026-12-21

- Added safe coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.8 - 2026-12-21

- Added label coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.9 - 2026-12-21

- Added fingerprint coverage for WhatIf safety and non-destructive operation contracts.

## 48.0.10 - 2026-12-21

- Added contract coverage for WhatIf safety and non-destructive operation contracts.

## 49.0.1 - 2026-12-21

- Added presence coverage for repository-relative paths and filesystem confinement.

## 49.0.2 - 2026-12-21

- Added summary coverage for repository-relative paths and filesystem confinement.

## 49.0.3 - 2026-12-21

- Added canonical coverage for repository-relative paths and filesystem confinement.

## 49.0.4 - 2026-12-21

- Added count coverage for repository-relative paths and filesystem confinement.

## 49.0.5 - 2026-12-21

- Added shape coverage for repository-relative paths and filesystem confinement.

## 49.0.6 - 2026-12-21

- Added bounded coverage for repository-relative paths and filesystem confinement.

## 49.0.7 - 2026-12-21

- Added safe coverage for repository-relative paths and filesystem confinement.

## 49.0.8 - 2026-12-21

- Added label coverage for repository-relative paths and filesystem confinement.

## 49.0.9 - 2026-12-21

- Added fingerprint coverage for repository-relative paths and filesystem confinement.

## 49.0.10 - 2026-12-21

- Added contract coverage for repository-relative paths and filesystem confinement.

## 50.0.1 - 2026-12-21

- Added presence coverage for manifest canonical lines and content digest integrity.

## 50.0.2 - 2026-12-21

- Added summary coverage for manifest canonical lines and content digest integrity.

## 50.0.3 - 2026-12-21

- Added canonical coverage for manifest canonical lines and content digest integrity.

## 50.0.4 - 2026-12-21

- Added count coverage for manifest canonical lines and content digest integrity.

## 50.0.5 - 2026-12-21

- Added shape coverage for manifest canonical lines and content digest integrity.

## 50.0.6 - 2026-12-21

- Added bounded coverage for manifest canonical lines and content digest integrity.

## 50.0.7 - 2026-12-21

- Added safe coverage for manifest canonical lines and content digest integrity.

## 50.0.8 - 2026-12-21

- Added label coverage for manifest canonical lines and content digest integrity.

## 50.0.9 - 2026-12-21

- Added fingerprint coverage for manifest canonical lines and content digest integrity.

## 50.0.10 - 2026-12-21

- Added contract coverage for manifest canonical lines and content digest integrity.

## 51.0.1 - 2026-12-21

- Added presence coverage for release metadata and changelog consistency.

## 51.0.2 - 2026-12-21

- Added summary coverage for release metadata and changelog consistency.

## 51.0.3 - 2026-12-21

- Added canonical coverage for release metadata and changelog consistency.

## 51.0.4 - 2026-12-21

- Added count coverage for release metadata and changelog consistency.

## 51.0.5 - 2026-12-21

- Added shape coverage for release metadata and changelog consistency.

## 51.0.6 - 2026-12-21

- Added bounded coverage for release metadata and changelog consistency.

## 51.0.7 - 2026-12-21

- Added safe coverage for release metadata and changelog consistency.

## 51.0.8 - 2026-12-21

- Added label coverage for release metadata and changelog consistency.

## 51.0.9 - 2026-12-21

- Added fingerprint coverage for release metadata and changelog consistency.

## 51.0.10 - 2026-12-21

- Added contract coverage for release metadata and changelog consistency.

## 52.0.1 - 2026-12-21

- Added presence coverage for annotated tag provenance and commit alignment.

## 52.0.2 - 2026-12-21

- Added summary coverage for annotated tag provenance and commit alignment.

## 52.0.3 - 2026-12-21

- Added canonical coverage for annotated tag provenance and commit alignment.

## 52.0.4 - 2026-12-21

- Added count coverage for annotated tag provenance and commit alignment.

## 52.0.5 - 2026-12-21

- Added shape coverage for annotated tag provenance and commit alignment.

## 52.0.6 - 2026-12-21

- Added bounded coverage for annotated tag provenance and commit alignment.

## 52.0.7 - 2026-12-21

- Added safe coverage for annotated tag provenance and commit alignment.

## 52.0.8 - 2026-12-21

- Added label coverage for annotated tag provenance and commit alignment.

## 52.0.9 - 2026-12-21

- Added fingerprint coverage for annotated tag provenance and commit alignment.

## 52.0.10 - 2026-12-21

- Added contract coverage for annotated tag provenance and commit alignment.

## 53.0.1 - 2026-12-21

- Added presence coverage for GitHub Actions permissions and trigger policy.

## 53.0.2 - 2026-12-21

- Added summary coverage for GitHub Actions permissions and trigger policy.

## 53.0.3 - 2026-12-21

- Added canonical coverage for GitHub Actions permissions and trigger policy.

## 53.0.4 - 2026-12-21

- Added count coverage for GitHub Actions permissions and trigger policy.

## 53.0.5 - 2026-12-21

- Added shape coverage for GitHub Actions permissions and trigger policy.

## 53.0.6 - 2026-12-21

- Added bounded coverage for GitHub Actions permissions and trigger policy.

## 53.0.7 - 2026-12-21

- Added safe coverage for GitHub Actions permissions and trigger policy.

## 53.0.8 - 2026-12-21

- Added label coverage for GitHub Actions permissions and trigger policy.

## 53.0.9 - 2026-12-21

- Added fingerprint coverage for GitHub Actions permissions and trigger policy.

## 53.0.10 - 2026-12-21

- Added contract coverage for GitHub Actions permissions and trigger policy.

## 54.0.1 - 2026-12-21

- Added presence coverage for Actions job graph and required dependency checks.

## 54.0.2 - 2026-12-21

- Added summary coverage for Actions job graph and required dependency checks.

## 54.0.3 - 2026-12-21

- Added canonical coverage for Actions job graph and required dependency checks.

## 54.0.4 - 2026-12-21

- Added count coverage for Actions job graph and required dependency checks.

## 54.0.5 - 2026-12-21

- Added shape coverage for Actions job graph and required dependency checks.

## 54.0.6 - 2026-12-21

- Added bounded coverage for Actions job graph and required dependency checks.

## 54.0.7 - 2026-12-21

- Added safe coverage for Actions job graph and required dependency checks.

## 54.0.8 - 2026-12-21

- Added label coverage for Actions job graph and required dependency checks.

## 54.0.9 - 2026-12-21

- Added fingerprint coverage for Actions job graph and required dependency checks.

## 54.0.10 - 2026-12-21

- Added contract coverage for Actions job graph and required dependency checks.

## 55.0.1 - 2026-12-21

- Added presence coverage for workflow concurrency and cancellation policy.

## 55.0.2 - 2026-12-21

- Added summary coverage for workflow concurrency and cancellation policy.

## 55.0.3 - 2026-12-21

- Added canonical coverage for workflow concurrency and cancellation policy.

## 55.0.4 - 2026-12-21

- Added count coverage for workflow concurrency and cancellation policy.

## 55.0.5 - 2026-12-21

- Added shape coverage for workflow concurrency and cancellation policy.

## 55.0.6 - 2026-12-21

- Added bounded coverage for workflow concurrency and cancellation policy.

## 55.0.7 - 2026-12-21

- Added safe coverage for workflow concurrency and cancellation policy.

## 55.0.8 - 2026-12-21

- Added label coverage for workflow concurrency and cancellation policy.

## 55.0.9 - 2026-12-21

- Added fingerprint coverage for workflow concurrency and cancellation policy.

## 55.0.10 - 2026-12-21

- Added contract coverage for workflow concurrency and cancellation policy.

## 56.0.1 - 2026-12-21

- Added presence coverage for remote provenance and upstream divergence records.

## 56.0.2 - 2026-12-21

- Added summary coverage for remote provenance and upstream divergence records.

## 56.0.3 - 2026-12-21

- Added canonical coverage for remote provenance and upstream divergence records.

## 56.0.4 - 2026-12-21

- Added count coverage for remote provenance and upstream divergence records.

## 56.0.5 - 2026-12-21

- Added shape coverage for remote provenance and upstream divergence records.

## 56.0.6 - 2026-12-21

- Added bounded coverage for remote provenance and upstream divergence records.

## 56.0.7 - 2026-12-21

- Added safe coverage for remote provenance and upstream divergence records.

## 56.0.8 - 2026-12-21

- Added label coverage for remote provenance and upstream divergence records.

## 56.0.9 - 2026-12-21

- Added fingerprint coverage for remote provenance and upstream divergence records.

## 56.0.10 - 2026-12-21

- Added contract coverage for remote provenance and upstream divergence records.

## 57.0.1 - 2026-12-21

- Added presence coverage for branch alignment and fork-only publication.

## 57.0.2 - 2026-12-21

- Added summary coverage for branch alignment and fork-only publication.

## 57.0.3 - 2026-12-21

- Added canonical coverage for branch alignment and fork-only publication.

## 57.0.4 - 2026-12-21

- Added count coverage for branch alignment and fork-only publication.

## 57.0.5 - 2026-12-21

- Added shape coverage for branch alignment and fork-only publication.

## 57.0.6 - 2026-12-21

- Added bounded coverage for branch alignment and fork-only publication.

## 57.0.7 - 2026-12-21

- Added safe coverage for branch alignment and fork-only publication.

## 57.0.8 - 2026-12-21

- Added label coverage for branch alignment and fork-only publication.

## 57.0.9 - 2026-12-21

- Added fingerprint coverage for branch alignment and fork-only publication.

## 57.0.10 - 2026-12-21

- Added contract coverage for branch alignment and fork-only publication.

## 58.0.1 - 2026-12-21

- Added presence coverage for release asset receipts and download integrity.

## 58.0.2 - 2026-12-21

- Added summary coverage for release asset receipts and download integrity.

## 58.0.3 - 2026-12-21

- Added canonical coverage for release asset receipts and download integrity.

## 58.0.4 - 2026-12-21

- Added count coverage for release asset receipts and download integrity.

## 58.0.5 - 2026-12-21

- Added shape coverage for release asset receipts and download integrity.

## 58.0.6 - 2026-12-21

- Added bounded coverage for release asset receipts and download integrity.

## 58.0.7 - 2026-12-21

- Added safe coverage for release asset receipts and download integrity.

## 58.0.8 - 2026-12-21

- Added label coverage for release asset receipts and download integrity.

## 58.0.9 - 2026-12-21

- Added fingerprint coverage for release asset receipts and download integrity.

## 58.0.10 - 2026-12-21

- Added contract coverage for release asset receipts and download integrity.

## 59.0.1 - 2026-12-21

- Added presence coverage for documentation parity and release heading contracts.

## 59.0.2 - 2026-12-21

- Added summary coverage for documentation parity and release heading contracts.

## 59.0.3 - 2026-12-21

- Added canonical coverage for documentation parity and release heading contracts.

## 59.0.4 - 2026-12-21

- Added count coverage for documentation parity and release heading contracts.

## 59.0.5 - 2026-12-21

- Added shape coverage for documentation parity and release heading contracts.

## 59.0.6 - 2026-12-21

- Added bounded coverage for documentation parity and release heading contracts.

## 59.0.7 - 2026-12-21

- Added safe coverage for documentation parity and release heading contracts.

## 59.0.8 - 2026-12-21

- Added label coverage for documentation parity and release heading contracts.

## 59.0.9 - 2026-12-21

- Added fingerprint coverage for documentation parity and release heading contracts.

## 59.0.10 - 2026-12-21

- Added contract coverage for documentation parity and release heading contracts.

## 60.0.1 - 2026-12-21

- Added presence coverage for README command inventory and usage discoverability.

## 60.0.2 - 2026-12-21

- Added summary coverage for README command inventory and usage discoverability.

## 60.0.3 - 2026-12-21

- Added canonical coverage for README command inventory and usage discoverability.

## 60.0.4 - 2026-12-21

- Added count coverage for README command inventory and usage discoverability.

## 60.0.5 - 2026-12-21

- Added shape coverage for README command inventory and usage discoverability.

## 60.0.6 - 2026-12-21

- Added bounded coverage for README command inventory and usage discoverability.

## 60.0.7 - 2026-12-21

- Added safe coverage for README command inventory and usage discoverability.

## 60.0.8 - 2026-12-21

- Added label coverage for README command inventory and usage discoverability.

## 60.0.9 - 2026-12-21

- Added fingerprint coverage for README command inventory and usage discoverability.

## 60.0.10 - 2026-12-21

- Added contract coverage for README command inventory and usage discoverability.

## 61.0.1 - 2026-12-21

- Added presence coverage for troubleshooting code mapping and operator guidance.

## 61.0.2 - 2026-12-21

- Added summary coverage for troubleshooting code mapping and operator guidance.

## 61.0.3 - 2026-12-21

- Added canonical coverage for troubleshooting code mapping and operator guidance.

## 61.0.4 - 2026-12-21

- Added count coverage for troubleshooting code mapping and operator guidance.

## 61.0.5 - 2026-12-21

- Added shape coverage for troubleshooting code mapping and operator guidance.

## 61.0.6 - 2026-12-21

- Added bounded coverage for troubleshooting code mapping and operator guidance.

## 61.0.7 - 2026-12-21

- Added safe coverage for troubleshooting code mapping and operator guidance.

## 61.0.8 - 2026-12-21

- Added label coverage for troubleshooting code mapping and operator guidance.

## 61.0.9 - 2026-12-21

- Added fingerprint coverage for troubleshooting code mapping and operator guidance.

## 61.0.10 - 2026-12-21

- Added contract coverage for troubleshooting code mapping and operator guidance.

## 62.0.1 - 2026-12-21

- Added presence coverage for verification guide host coverage and command order.

## 62.0.2 - 2026-12-21

- Added summary coverage for verification guide host coverage and command order.

## 62.0.3 - 2026-12-21

- Added canonical coverage for verification guide host coverage and command order.

## 62.0.4 - 2026-12-21

- Added count coverage for verification guide host coverage and command order.

## 62.0.5 - 2026-12-21

- Added shape coverage for verification guide host coverage and command order.

## 62.0.6 - 2026-12-21

- Added bounded coverage for verification guide host coverage and command order.

## 62.0.7 - 2026-12-21

- Added safe coverage for verification guide host coverage and command order.

## 62.0.8 - 2026-12-21

- Added label coverage for verification guide host coverage and command order.

## 62.0.9 - 2026-12-21

- Added fingerprint coverage for verification guide host coverage and command order.

## 62.0.10 - 2026-12-21

- Added contract coverage for verification guide host coverage and command order.

## 63.0.1 - 2026-12-21

- Added presence coverage for rollback guidance and annotated-tag recovery.

## 63.0.2 - 2026-12-21

- Added summary coverage for rollback guidance and annotated-tag recovery.

## 63.0.3 - 2026-12-21

- Added canonical coverage for rollback guidance and annotated-tag recovery.

## 63.0.4 - 2026-12-21

- Added count coverage for rollback guidance and annotated-tag recovery.

## 63.0.5 - 2026-12-21

- Added shape coverage for rollback guidance and annotated-tag recovery.

## 63.0.6 - 2026-12-21

- Added bounded coverage for rollback guidance and annotated-tag recovery.

## 63.0.7 - 2026-12-21

- Added safe coverage for rollback guidance and annotated-tag recovery.

## 63.0.8 - 2026-12-21

- Added label coverage for rollback guidance and annotated-tag recovery.

## 63.0.9 - 2026-12-21

- Added fingerprint coverage for rollback guidance and annotated-tag recovery.

## 63.0.10 - 2026-12-21

- Added contract coverage for rollback guidance and annotated-tag recovery.

## 64.0.1 - 2026-12-21

- Added presence coverage for bounded filesystem enumeration and scan limits.

## 64.0.2 - 2026-12-21

- Added summary coverage for bounded filesystem enumeration and scan limits.

## 64.0.3 - 2026-12-21

- Added canonical coverage for bounded filesystem enumeration and scan limits.

## 64.0.4 - 2026-12-21

- Added count coverage for bounded filesystem enumeration and scan limits.

## 64.0.5 - 2026-12-21

- Added shape coverage for bounded filesystem enumeration and scan limits.

## 64.0.6 - 2026-12-21

- Added bounded coverage for bounded filesystem enumeration and scan limits.

## 64.0.7 - 2026-12-21

- Added safe coverage for bounded filesystem enumeration and scan limits.

## 64.0.8 - 2026-12-21

- Added label coverage for bounded filesystem enumeration and scan limits.

## 64.0.9 - 2026-12-21

- Added fingerprint coverage for bounded filesystem enumeration and scan limits.

## 64.0.10 - 2026-12-21

- Added contract coverage for bounded filesystem enumeration and scan limits.

## 65.0.1 - 2026-12-21

- Added presence coverage for bounded text reads and input-size limits.

## 65.0.2 - 2026-12-21

- Added summary coverage for bounded text reads and input-size limits.

## 65.0.3 - 2026-12-21

- Added canonical coverage for bounded text reads and input-size limits.

## 65.0.4 - 2026-12-21

- Added count coverage for bounded text reads and input-size limits.

## 65.0.5 - 2026-12-21

- Added shape coverage for bounded text reads and input-size limits.

## 65.0.6 - 2026-12-21

- Added bounded coverage for bounded text reads and input-size limits.

## 65.0.7 - 2026-12-21

- Added safe coverage for bounded text reads and input-size limits.

## 65.0.8 - 2026-12-21

- Added label coverage for bounded text reads and input-size limits.

## 65.0.9 - 2026-12-21

- Added fingerprint coverage for bounded text reads and input-size limits.

## 65.0.10 - 2026-12-21

- Added contract coverage for bounded text reads and input-size limits.

## 66.0.1 - 2026-12-21

- Added presence coverage for bounded output records and deterministic summaries.

## 66.0.2 - 2026-12-21

- Added summary coverage for bounded output records and deterministic summaries.

## 66.0.3 - 2026-12-21

- Added canonical coverage for bounded output records and deterministic summaries.

## 66.0.4 - 2026-12-21

- Added count coverage for bounded output records and deterministic summaries.

## 66.0.5 - 2026-12-21

- Added shape coverage for bounded output records and deterministic summaries.

## 66.0.6 - 2026-12-21

- Added bounded coverage for bounded output records and deterministic summaries.

## 66.0.7 - 2026-12-21

- Added safe coverage for bounded output records and deterministic summaries.

## 66.0.8 - 2026-12-21

- Added label coverage for bounded output records and deterministic summaries.

## 66.0.9 - 2026-12-21

- Added fingerprint coverage for bounded output records and deterministic summaries.

## 66.0.10 - 2026-12-21

- Added contract coverage for bounded output records and deterministic summaries.

## 67.0.1 - 2026-12-21

- Added presence coverage for timeout policy and deadline propagation.

## 67.0.2 - 2026-12-21

- Added summary coverage for timeout policy and deadline propagation.

## 67.0.3 - 2026-12-21

- Added canonical coverage for timeout policy and deadline propagation.

## 67.0.4 - 2026-12-21

- Added count coverage for timeout policy and deadline propagation.

## 67.0.5 - 2026-12-21

- Added shape coverage for timeout policy and deadline propagation.

## 67.0.6 - 2026-12-21

- Added bounded coverage for timeout policy and deadline propagation.

## 67.0.7 - 2026-12-21

- Added safe coverage for timeout policy and deadline propagation.

## 67.0.8 - 2026-12-21

- Added label coverage for timeout policy and deadline propagation.

## 67.0.9 - 2026-12-21

- Added fingerprint coverage for timeout policy and deadline propagation.

## 67.0.10 - 2026-12-21

- Added contract coverage for timeout policy and deadline propagation.

## 68.0.1 - 2026-12-21

- Added presence coverage for retry budgets and bounded transient recovery.

## 68.0.2 - 2026-12-21

- Added summary coverage for retry budgets and bounded transient recovery.

## 68.0.3 - 2026-12-21

- Added canonical coverage for retry budgets and bounded transient recovery.

## 68.0.4 - 2026-12-21

- Added count coverage for retry budgets and bounded transient recovery.

## 68.0.5 - 2026-12-21

- Added shape coverage for retry budgets and bounded transient recovery.

## 68.0.6 - 2026-12-21

- Added bounded coverage for retry budgets and bounded transient recovery.

## 68.0.7 - 2026-12-21

- Added safe coverage for retry budgets and bounded transient recovery.

## 68.0.8 - 2026-12-21

- Added label coverage for retry budgets and bounded transient recovery.

## 68.0.9 - 2026-12-21

- Added fingerprint coverage for retry budgets and bounded transient recovery.

## 68.0.10 - 2026-12-21

- Added contract coverage for retry budgets and bounded transient recovery.

## 69.0.1 - 2026-12-21

- Added presence coverage for redaction of tokens, secrets, and credentials.

## 69.0.2 - 2026-12-21

- Added summary coverage for redaction of tokens, secrets, and credentials.

## 69.0.3 - 2026-12-21

- Added canonical coverage for redaction of tokens, secrets, and credentials.

## 69.0.4 - 2026-12-21

- Added count coverage for redaction of tokens, secrets, and credentials.

## 69.0.5 - 2026-12-21

- Added shape coverage for redaction of tokens, secrets, and credentials.

## 69.0.6 - 2026-12-21

- Added bounded coverage for redaction of tokens, secrets, and credentials.

## 69.0.7 - 2026-12-21

- Added safe coverage for redaction of tokens, secrets, and credentials.

## 69.0.8 - 2026-12-21

- Added label coverage for redaction of tokens, secrets, and credentials.

## 69.0.9 - 2026-12-21

- Added fingerprint coverage for redaction of tokens, secrets, and credentials.

## 69.0.10 - 2026-12-21

- Added contract coverage for redaction of tokens, secrets, and credentials.

## 70.0.1 - 2026-12-21

- Added presence coverage for safe proxy URI validation and authority constraints.

## 70.0.2 - 2026-12-21

- Added summary coverage for safe proxy URI validation and authority constraints.

## 70.0.3 - 2026-12-21

- Added canonical coverage for safe proxy URI validation and authority constraints.

## 70.0.4 - 2026-12-21

- Added count coverage for safe proxy URI validation and authority constraints.

## 70.0.5 - 2026-12-21

- Added shape coverage for safe proxy URI validation and authority constraints.

## 70.0.6 - 2026-12-21

- Added bounded coverage for safe proxy URI validation and authority constraints.

## 70.0.7 - 2026-12-21

- Added safe coverage for safe proxy URI validation and authority constraints.

## 70.0.8 - 2026-12-21

- Added label coverage for safe proxy URI validation and authority constraints.

## 70.0.9 - 2026-12-21

- Added fingerprint coverage for safe proxy URI validation and authority constraints.

## 70.0.10 - 2026-12-21

- Added contract coverage for safe proxy URI validation and authority constraints.

## 71.0.1 - 2026-12-21

- Added presence coverage for stable error contexts and machine-readable codes.

## 71.0.2 - 2026-12-21

- Added summary coverage for stable error contexts and machine-readable codes.

## 71.0.3 - 2026-12-21

- Added canonical coverage for stable error contexts and machine-readable codes.

## 71.0.4 - 2026-12-21

- Added count coverage for stable error contexts and machine-readable codes.

## 71.0.5 - 2026-12-21

- Added shape coverage for stable error contexts and machine-readable codes.

## 71.0.6 - 2026-12-21

- Added bounded coverage for stable error contexts and machine-readable codes.

## 71.0.7 - 2026-12-21

- Added safe coverage for stable error contexts and machine-readable codes.

## 71.0.8 - 2026-12-21

- Added label coverage for stable error contexts and machine-readable codes.

## 71.0.9 - 2026-12-21

- Added fingerprint coverage for stable error contexts and machine-readable codes.

## 71.0.10 - 2026-12-21

- Added contract coverage for stable error contexts and machine-readable codes.

## 72.0.1 - 2026-12-21

- Added presence coverage for unsafe input rejection and security boundary tests.

## 72.0.2 - 2026-12-21

- Added summary coverage for unsafe input rejection and security boundary tests.

## 72.0.3 - 2026-12-21

- Added canonical coverage for unsafe input rejection and security boundary tests.

## 72.0.4 - 2026-12-21

- Added count coverage for unsafe input rejection and security boundary tests.

## 72.0.5 - 2026-12-21

- Added shape coverage for unsafe input rejection and security boundary tests.

## 72.0.6 - 2026-12-21

- Added bounded coverage for unsafe input rejection and security boundary tests.

## 72.0.7 - 2026-12-21

- Added safe coverage for unsafe input rejection and security boundary tests.

## 72.0.8 - 2026-12-21

- Added label coverage for unsafe input rejection and security boundary tests.

## 72.0.9 - 2026-12-21

- Added fingerprint coverage for unsafe input rejection and security boundary tests.

## 72.0.10 - 2026-12-21

- Added contract coverage for unsafe input rejection and security boundary tests.

## 73.0.1 - 2026-12-21

- Added presence coverage for credential-free fixtures and secret-safe test data.

## 73.0.2 - 2026-12-21

- Added summary coverage for credential-free fixtures and secret-safe test data.

## 73.0.3 - 2026-12-21

- Added canonical coverage for credential-free fixtures and secret-safe test data.

## 73.0.4 - 2026-12-21

- Added count coverage for credential-free fixtures and secret-safe test data.

## 73.0.5 - 2026-12-21

- Added shape coverage for credential-free fixtures and secret-safe test data.

## 73.0.6 - 2026-12-21

- Added bounded coverage for credential-free fixtures and secret-safe test data.

## 73.0.7 - 2026-12-21

- Added safe coverage for credential-free fixtures and secret-safe test data.

## 73.0.8 - 2026-12-21

- Added label coverage for credential-free fixtures and secret-safe test data.

## 73.0.9 - 2026-12-21

- Added fingerprint coverage for credential-free fixtures and secret-safe test data.

## 73.0.10 - 2026-12-21

- Added contract coverage for credential-free fixtures and secret-safe test data.

## 74.0.1 - 2026-12-21

- Added presence coverage for cross-host JSON shape and nested structure parity.

## 74.0.2 - 2026-12-21

- Added summary coverage for cross-host JSON shape and nested structure parity.

## 74.0.3 - 2026-12-21

- Added canonical coverage for cross-host JSON shape and nested structure parity.

## 74.0.4 - 2026-12-21

- Added count coverage for cross-host JSON shape and nested structure parity.

## 74.0.5 - 2026-12-21

- Added shape coverage for cross-host JSON shape and nested structure parity.

## 74.0.6 - 2026-12-21

- Added bounded coverage for cross-host JSON shape and nested structure parity.

## 74.0.7 - 2026-12-21

- Added safe coverage for cross-host JSON shape and nested structure parity.

## 74.0.8 - 2026-12-21

- Added label coverage for cross-host JSON shape and nested structure parity.

## 74.0.9 - 2026-12-21

- Added fingerprint coverage for cross-host JSON shape and nested structure parity.

## 74.0.10 - 2026-12-21

- Added contract coverage for cross-host JSON shape and nested structure parity.

## 75.0.1 - 2026-12-21

- Added presence coverage for JSON null and empty-array semantics.

## 75.0.2 - 2026-12-21

- Added summary coverage for JSON null and empty-array semantics.

## 75.0.3 - 2026-12-21

- Added canonical coverage for JSON null and empty-array semantics.

## 75.0.4 - 2026-12-21

- Added count coverage for JSON null and empty-array semantics.

## 75.0.5 - 2026-12-21

- Added shape coverage for JSON null and empty-array semantics.

## 75.0.6 - 2026-12-21

- Added bounded coverage for JSON null and empty-array semantics.

## 75.0.7 - 2026-12-21

- Added safe coverage for JSON null and empty-array semantics.

## 75.0.8 - 2026-12-21

- Added label coverage for JSON null and empty-array semantics.

## 75.0.9 - 2026-12-21

- Added fingerprint coverage for JSON null and empty-array semantics.

## 75.0.10 - 2026-12-21

- Added contract coverage for JSON null and empty-array semantics.

## 76.0.1 - 2026-12-21

- Added presence coverage for canonical ordering and culture-independent sorting.

## 76.0.2 - 2026-12-21

- Added summary coverage for canonical ordering and culture-independent sorting.

## 76.0.3 - 2026-12-21

- Added canonical coverage for canonical ordering and culture-independent sorting.

## 76.0.4 - 2026-12-21

- Added count coverage for canonical ordering and culture-independent sorting.

## 76.0.5 - 2026-12-21

- Added shape coverage for canonical ordering and culture-independent sorting.

## 76.0.6 - 2026-12-21

- Added bounded coverage for canonical ordering and culture-independent sorting.

## 76.0.7 - 2026-12-21

- Added safe coverage for canonical ordering and culture-independent sorting.

## 76.0.8 - 2026-12-21

- Added label coverage for canonical ordering and culture-independent sorting.

## 76.0.9 - 2026-12-21

- Added fingerprint coverage for canonical ordering and culture-independent sorting.

## 76.0.10 - 2026-12-21

- Added contract coverage for canonical ordering and culture-independent sorting.

## 77.0.1 - 2026-12-21

- Added presence coverage for schema compatibility and additive-field policy.

## 77.0.2 - 2026-12-21

- Added summary coverage for schema compatibility and additive-field policy.

## 77.0.3 - 2026-12-21

- Added canonical coverage for schema compatibility and additive-field policy.

## 77.0.4 - 2026-12-21

- Added count coverage for schema compatibility and additive-field policy.

## 77.0.5 - 2026-12-21

- Added shape coverage for schema compatibility and additive-field policy.

## 77.0.6 - 2026-12-21

- Added bounded coverage for schema compatibility and additive-field policy.

## 77.0.7 - 2026-12-21

- Added safe coverage for schema compatibility and additive-field policy.

## 77.0.8 - 2026-12-21

- Added label coverage for schema compatibility and additive-field policy.

## 77.0.9 - 2026-12-21

- Added fingerprint coverage for schema compatibility and additive-field policy.

## 77.0.10 - 2026-12-21

- Added contract coverage for schema compatibility and additive-field policy.

## 78.0.1 - 2026-12-21

- Added presence coverage for cross-command integration receipts and consistency.

## 78.0.2 - 2026-12-21

- Added summary coverage for cross-command integration receipts and consistency.

## 78.0.3 - 2026-12-21

- Added canonical coverage for cross-command integration receipts and consistency.

## 78.0.4 - 2026-12-21

- Added count coverage for cross-command integration receipts and consistency.

## 78.0.5 - 2026-12-21

- Added shape coverage for cross-command integration receipts and consistency.

## 78.0.6 - 2026-12-21

- Added bounded coverage for cross-command integration receipts and consistency.

## 78.0.7 - 2026-12-21

- Added safe coverage for cross-command integration receipts and consistency.

## 78.0.8 - 2026-12-21

- Added label coverage for cross-command integration receipts and consistency.

## 78.0.9 - 2026-12-21

- Added fingerprint coverage for cross-command integration receipts and consistency.

## 78.0.10 - 2026-12-21

- Added contract coverage for cross-command integration receipts and consistency.

## 79.0.1 - 2026-12-21

- Added presence coverage for operability receipts and maintenance-run summaries.

## 79.0.2 - 2026-12-21

- Added summary coverage for operability receipts and maintenance-run summaries.

## 79.0.3 - 2026-12-21

- Added canonical coverage for operability receipts and maintenance-run summaries.

## 79.0.4 - 2026-12-21

- Added count coverage for operability receipts and maintenance-run summaries.

## 79.0.5 - 2026-12-21

- Added shape coverage for operability receipts and maintenance-run summaries.

## 79.0.6 - 2026-12-21

- Added bounded coverage for operability receipts and maintenance-run summaries.

## 79.0.7 - 2026-12-21

- Added safe coverage for operability receipts and maintenance-run summaries.

## 79.0.8 - 2026-12-21

- Added label coverage for operability receipts and maintenance-run summaries.

## 79.0.9 - 2026-12-21

- Added fingerprint coverage for operability receipts and maintenance-run summaries.

## 79.0.10 - 2026-12-21

- Added contract coverage for operability receipts and maintenance-run summaries.

## 80.0.1 - 2026-12-21

- Added presence coverage for dual-host reproducibility and deterministic evidence.

## 80.0.2 - 2026-12-21

- Added summary coverage for dual-host reproducibility and deterministic evidence.

## 80.0.3 - 2026-12-21

- Added canonical coverage for dual-host reproducibility and deterministic evidence.

## 80.0.4 - 2026-12-21

- Added count coverage for dual-host reproducibility and deterministic evidence.

## 80.0.5 - 2026-12-21

- Added shape coverage for dual-host reproducibility and deterministic evidence.

## 80.0.6 - 2026-12-21

- Added bounded coverage for dual-host reproducibility and deterministic evidence.

## 80.0.7 - 2026-12-21

- Added safe coverage for dual-host reproducibility and deterministic evidence.

## 80.0.8 - 2026-12-21

- Added label coverage for dual-host reproducibility and deterministic evidence.

## 80.0.9 - 2026-12-21

- Added fingerprint coverage for dual-host reproducibility and deterministic evidence.

## 80.0.10 - 2026-12-21

- Added contract coverage for dual-host reproducibility and deterministic evidence.

## 81.0.1 - 2026-12-21

- Added presence coverage for final delivery integration and release closure.

## 81.0.2 - 2026-12-21

- Added summary coverage for final delivery integration and release closure.

## 81.0.3 - 2026-12-21

- Added canonical coverage for final delivery integration and release closure.

## 81.0.4 - 2026-12-21

- Added count coverage for final delivery integration and release closure.

## 81.0.5 - 2026-12-21

- Added shape coverage for final delivery integration and release closure.

## 81.0.6 - 2026-12-21

- Added bounded coverage for final delivery integration and release closure.

## 81.0.7 - 2026-12-21

- Added safe coverage for final delivery integration and release closure.

## 81.0.8 - 2026-12-21

- Added label coverage for final delivery integration and release closure.

## 81.0.9 - 2026-12-21

- Added fingerprint coverage for final delivery integration and release closure.

## 81.0.10 - 2026-12-21

- Added contract coverage for final delivery integration and release closure.

## 81.1.0 - 2026-12-21

- Fixed default startup and preserved empty, single, quoted and timestamp-like arguments across Windows PowerShell 5.1 and PowerShell 7.
- Matched listeners by address and port, restored IPv6 discovery, classified failures without localized exception matching, and bounded each protocol exchange by a shared deadline.
- Reused proxy validation in launcher and status output. Invalid configurations fail closed; diagnostic errors avoid raw credentials, JSON excerpts and HTTP reason phrases.
- Forced direct and proxied curl routes separately, even under `NO_PROXY=*`. Endpoint URLs in reports omit the path, query and fragment.
- Preserved explicit app paths in dynamic shortcuts and restricted removal to shortcuts targeting this checkout.
- Added a portable 12-file Windows ZIP, isolated child-process and loopback tests, byte-stable release manifests and tag-aware CI verification.

See [release notes](docs/RELEASE-81.1.0.md) for migration and test details.

## 81.1.1 - 2026-12-21

- Fixed curl configuration parsing under Windows PowerShell 5.1 when a redirected stdin writer inherits a UTF-8 BOM. The caller's encoding is restored immediately after creating the child process.
- Added a forced-BOM regression and explicit route counts for both PowerShell hosts. The route assertions are unchanged.
- Supersedes the unreleased `v81.1.0` tag. Includes the [runtime and portable package improvements](docs/RELEASE-81.1.1.md).

## 81.1.2 - 2026-12-21

- Fixed tagged Windows builds: the old checkout action replaced the runner's annotated tag with its target commit. Pin checkout v7.0.1, keep full history and do not persist checkout credentials.
- Require the release tag's internal name as well as its title, type, direct target and version. Report the verified tag object separately from the commit. Exercise missing, stale, flattened, wrong-title and aliased refs in a disposable repository.
- Includes the launcher and curl fixes from the unreleased `v81.1.0` and `v81.1.1` tags. See [release notes](docs/RELEASE-81.1.2.md).

## 82.0.1 - 2026-12-22

- [Fix / windows-switches](docs/RELEASE-82.0.1.md): Fix proxy switch detection in raw Windows argument strings. Keep the proxy when a quoted description mentions a server switch.

## 82.0.2 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.2.md): Keep the bypass rules when a quoted description resembles a bypass switch.

## 82.0.3 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.3.md): Recognize a quoted standalone proxy switch followed by its value.

## 82.0.4 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.4.md): Recognize quoted bypass tokens without injecting a second copy.

## 82.0.5 - 2026-12-22

- [Change / windows-switches](docs/RELEASE-82.0.5.md): Treat arguments after the option terminator as data in raw mode.

## 82.0.6 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.6.md): Honor the same option terminator for a JSON argument array.

## 82.0.7 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.7.md): Preserve a literal escaped quote before a switch-shaped substring.

## 82.0.8 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.8.md): Parse tabs between options without rewriting their original spacing.

## 82.0.9 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.9.md): Round-trip empty arguments and trailing slashes through the Windows renderer.

## 82.0.10 - 2026-12-22

- [Regression / windows-switches](docs/RELEASE-82.0.10.md): Do not suppress injection for similarly named switches or embedded equals signs.

## 83.0.1 - 2026-12-22

- [Fix / json-arguments](docs/RELEASE-83.0.1.md): Fix host-dependent JSON argument parsing. Reject single-quoted strings on Windows PowerShell.

## 83.0.2 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.2.md): Reject a trailing comma even if the host JSON reader tolerates it.

## 83.0.3 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.3.md): Reject comments between values and after the closing bracket.

## 83.0.4 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.4.md): Preserve literal date syntax and its original timezone spelling.

## 83.0.5 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.5.md): Decode the JSON escape alphabet without interpreting a second escape layer.

## 83.0.6 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.6.md): Reject isolated surrogate halves without echoing the original argument.

## 83.0.7 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.7.md): Preserve valid surrogate pairs together with non-ASCII BMP code points.

## 83.0.8 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.8.md): Reject unescaped controls but preserve escaped tabs in a string.

## 83.0.9 - 2026-12-22

- [Regression / json-arguments](docs/RELEASE-83.0.9.md): Accept JSON spaces and line breaks but not a non-breaking delimiter.

## 83.0.10 - 2026-12-22

- [Change / json-arguments](docs/RELEASE-83.0.10.md): Bound an oversized argument document before tokenization.

## 84.0.1 - 2026-12-22

- [Fix / settings-grammar](docs/RELEASE-84.0.1.md): Fix ambiguous and host-specific settings documents. Reject duplicate proxy fields instead of using the last value.

## 84.0.2 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.2.md): Reject a second remote permission regardless of key casing.

## 84.0.3 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.3.md): Compare escaped configuration names after decoding Unicode escapes.

## 84.0.4 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.4.md): Disallow a trailing comma after a configuration field.

## 84.0.5 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.5.md): Separate real JSON comments from comment-like text inside values.

## 84.0.6 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.6.md): Reject single-quoted object names without disclosing their contents.

## 84.0.7 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.7.md): Require one complete object and no trailing root value.

## 84.0.8 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.8.md): Reject malformed and overflowing integers before binding timeouts.

## 84.0.9 - 2026-12-22

- [Regression / settings-grammar](docs/RELEASE-84.0.9.md): Preserve argument strings that resemble dates, punctuation or object syntax.

## 84.0.10 - 2026-12-22

- [Change / settings-grammar](docs/RELEASE-84.0.10.md): Expose duplicate settings as an actionable context before discovery.

## 85.0.1 - 2026-12-22

- [Fix / bounded-files](docs/RELEASE-85.0.1.md): Fix size checks and decoding on the same opened file. Accept exactly the byte limit without a wildcard path expansion.

## 85.0.2 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.2.md): Reject oversized input without copying its path into the error.

## 85.0.3 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.3.md): Count UTF-8 bytes rather than decoded characters at the safety boundary.

## 85.0.4 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.4.md): Remove a single UTF-8 byte-order mark but keep a second content marker.

## 85.0.5 - 2026-12-22

- [Change / bounded-files](docs/RELEASE-85.0.5.md): Accept marked little and big endian UTF-16 settings.

## 85.0.6 - 2026-12-22

- [Change / bounded-files](docs/RELEASE-85.0.6.md): Prefer a four-byte Unicode signature over its UTF-16 prefix.

## 85.0.7 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.7.md): Reject incomplete UTF-8 and UTF-16 instead of inserting replacement characters.

## 85.0.8 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.8.md): Distinguish zero bytes from a missing or unreadable settings file.

## 85.0.9 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.9.md): Release a read handle after a decoder failure and allow an immediate rewrite.

## 85.0.10 - 2026-12-22

- [Regression / bounded-files](docs/RELEASE-85.0.10.md): Report an exclusive sharing conflict without exposing a local path.

## 86.0.1 - 2026-12-22

- [Change / argument-list](docs/RELEASE-86.0.1.md): Load structured startup arguments from launcher settings. Read settings arguments without flattening their boundaries.

## 86.0.2 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.2.md): Distinguish an omitted list from an explicitly empty one.

## 86.0.3 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.3.md): Reject raw and structured values in the same settings document.

## 86.0.4 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.4.md): Reject an explicit null, a scalar or an object in place of the array.

## 86.0.5 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.5.md): Reject non-string and nested list entries rather than stringifying them.

## 86.0.6 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.6.md): Reject embedded NULs before Windows receives a truncated value.

## 86.0.7 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.7.md): Decode Unicode and quoted commas without swallowing a following setting.

## 86.0.8 - 2026-12-22

- [Change / argument-list](docs/RELEASE-86.0.8.md): Report the configured argument mode and token count without the values.

## 86.0.9 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.9.md): Count actual Windows arguments rather than splitting quoted raw text on spaces.

## 86.0.10 - 2026-12-22

- [Regression / argument-list](docs/RELEASE-86.0.10.md): Verify configured array arguments through the real Windows child process.

## 87.0.1 - 2026-12-22

- [Change / command-budget](docs/RELEASE-87.0.1.md): Validate the full Windows command line before starting the process. Measure the command line even when there are no arguments.

## 87.0.2 - 2026-12-22

- [Change / command-budget](docs/RELEASE-87.0.2.md): Reject too many UTF-16 units even when the argument count is small.

## 87.0.3 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.3.md): Permit the exact command line budget and reject the next character.

## 87.0.4 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.4.md): Include both Chromium switches in the final process budget.

## 87.0.5 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.5.md): Measure supplementary characters as two UTF-16 units.

## 87.0.6 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.6.md): Account for argument quoting and escaped trailing slashes.

## 87.0.7 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.7.md): Reject embedded NULs before constructing the child environment.

## 87.0.8 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.8.md): Classify the overlength rejection as an argument error.

## 87.0.9 - 2026-12-22

- [Regression / command-budget](docs/RELEASE-87.0.9.md): Count separators for an array of intentionally empty arguments.

## 87.0.10 - 2026-12-22

- [Change / command-budget](docs/RELEASE-87.0.10.md): Reject a raw argument tail before tokenizing an oversized input.

## 88.0.1 - 2026-12-22

- [Change / numeric-endpoints](docs/RELEASE-88.0.1.md): Restrict numeric host parsing to dotted decimal. Require four decimal components rather than a shortened pair.

## 88.0.2 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.2.md): Reject three-component network shorthand.

## 88.0.3 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.3.md): Reject ambiguous padding in an address component.

## 88.0.4 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.4.md): Check octet bounds before constructing a URI.

## 88.0.5 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.5.md): Reject empty octets rather than treating them as zero.

## 88.0.6 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.6.md): Check the address component count before normalizing.

## 88.0.7 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.7.md): Preserve addresses containing a boundary octet.

## 88.0.8 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.8.md): Leave ordinary hostnames that start with numbers to the DNS checker.

## 88.0.9 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.9.md): Keep an explicit port with leading decimal zeroes on a valid address.

## 88.0.10 - 2026-12-22

- [Regression / numeric-endpoints](docs/RELEASE-88.0.10.md): Apply canonical spelling even for explicitly configured remote endpoints.

## 89.0.1 - 2026-12-22

- [Change / dns-labels](docs/RELEASE-89.0.1.md): Validate proxy DNS labels before constructing a URI. Require a label before the root dot.

## 89.0.2 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.2.md): Reject consecutive dots between labels.

## 89.0.3 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.3.md): Disallow edge hyphens on the first or a later label.

## 89.0.4 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.4.md): Enforce the 63-character per-label boundary.

## 89.0.5 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.5.md): Account for the full DNS name including separators.

## 89.0.6 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.6.md): Reject service-record underscores in a destination host.

## 89.0.7 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.7.md): Retain a final dot on an absolute DNS name.

## 89.0.8 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.8.md): Accept an internationalized name in ASCII form.

## 89.0.9 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.9.md): Allow a single enterprise DNS label with an internal hyphen.

## 89.0.10 - 2026-12-22

- [Regression / dns-labels](docs/RELEASE-89.0.10.md): Keep bracketed IPv6 outside the DNS label validator.

## 90.0.1 - 2026-12-22

- [Change / connect-targets](docs/RELEASE-90.0.1.md): Apply hostname validation to CONNECT probe destinations. Reject incomplete dotted decimal CONNECT targets.

## 90.0.2 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.2.md): Disallow padded octets for the configured target.

## 90.0.3 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.3.md): Check the numeric range of the last component.

## 90.0.4 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.4.md): Require ordinary DNS label edges for the target.

## 90.0.5 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.5.md): Check target lengths before building a request.

## 90.0.6 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.6.md): Only allow explicit ports in range.

## 90.0.7 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.7.md): Require complete bracketed IPv6 destinations.

## 90.0.8 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.8.md): Reject path and query components in a host and port pair.

## 90.0.9 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.9.md): Normalize DNS case and decimal target ports without changing rooted names.

## 90.0.10 - 2026-12-22

- [Regression / connect-targets](docs/RELEASE-90.0.10.md): Render compressed IPv6 targets with their brackets and explicit port.

## 91.0.1 - 2026-12-22

- [Fix / bypass-input](docs/RELEASE-91.0.1.md): Fix invisible control characters in Chromium bypass settings. Reject a tab instead of accepting an invisible token boundary.

## 91.0.2 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.2.md): Reject an embedded terminal escape and the delete control.

## 91.0.3 - 2026-12-22

- [Change / bypass-input](docs/RELEASE-91.0.3.md): Reject Unicode line and paragraph separators.

## 91.0.4 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.4.md): Treat a list of separators as an explicit invalid setting.

## 91.0.5 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.5.md): Retain the first spelling and order for case-insensitive duplicates.

## 91.0.6 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.6.md): Leave Chromium local-name and wildcard expressions intact.

## 91.0.7 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.7.md): Keep the port on a bracketed IPv6 bypass entry.

## 91.0.8 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.8.md): Render the normalized list as one child argument including embedded spaces.

## 91.0.9 - 2026-12-22

- [Regression / bypass-input](docs/RELEASE-91.0.9.md): Surface invalid settings as a bypass-specific configuration context.

## 91.0.10 - 2026-12-22

- [Change / bypass-input](docs/RELEASE-91.0.10.md): Check the bypass field size before allocating token collections.

## 92.0.1 - 2026-12-22

- [Change / config-snapshot](docs/RELEASE-92.0.1.md): Read settings and their origin in one pass. Report an optional absent file without inventing supplied settings.

## 92.0.2 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.2.md): Keep the existing plain settings API free of wrapper fields.

## 92.0.3 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.3.md): Distinguish an empty profile from a missing file without reading registry settings.

## 92.0.4 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.4.md): Recognize an explicitly specified false that matches the default.

## 92.0.5 - 2026-12-22

- [Change / config-snapshot](docs/RELEASE-92.0.5.md): Normalize field spelling and order independently of input property order.

## 92.0.6 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.6.md): Do not lose an intentionally empty argument array in a snapshot.

## 92.0.7 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.7.md): Never accept a directory or a missing required profile as defaults.

## 92.0.8 - 2026-12-22

- [Change / config-snapshot](docs/RELEASE-92.0.8.md): Read hidden local profile files using literal paths.

## 92.0.9 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.9.md): Read the file only once when returning values and provenance.

## 92.0.10 - 2026-12-22

- [Regression / config-snapshot](docs/RELEASE-92.0.10.md): Fail closed on unreadable optional settings without leaking the path.

## 93.0.1 - 2026-12-22

- [Change / offline-check](docs/RELEASE-93.0.1.md): Inspect a profile without discovery, process queries or network traffic. Add an offline configuration report distinct from runtime health.

## 93.0.2 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.2.md): Do not read registry settings or inspect processes in file-only mode.

## 93.0.3 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.3.md): Validate an unbound loopback endpoint without requiring a listening port.

## 93.0.4 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.4.md): Enforce the file remote policy without doing a DNS lookup.

## 93.0.5 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.5.md): Check explicit remote permission without displaying the address or target.

## 93.0.6 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.6.md): Do not emit unrecognized property names or values on parser errors.

## 93.0.7 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.7.md): Reject conflicting profile selection switches rather than silently ignoring a path.

## 93.0.8 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.8.md): Make runtime-only overrides explicit errors in file inspection mode.

## 93.0.9 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.9.md): Offer single-line compact failure output for a missing explicit profile.

## 93.0.10 - 2026-12-22

- [Regression / offline-check](docs/RELEASE-93.0.10.md): Exercise the distributed example as an offline configuration check.

## 94.0.1 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.1.md): Classify file, parsing and field problems in offline status. Identify a directory supplied instead of a JSON profile.

## 94.0.2 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.2.md): Distinguish a top-level array from malformed JSON.

## 94.0.3 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.3.md): Separate incomplete JSON from filesystem errors.

## 94.0.4 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.4.md): Detect a damaged Unicode input before JSON tokenization.

## 94.0.5 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.5.md): Call out the one MiB file size ceiling separately.

## 94.0.6 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.6.md): Classify sharing errors without disclosing a filesystem path.

## 94.0.7 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.7.md): Separate competing raw and array arguments from field type errors.

## 94.0.8 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.8.md): Point to the startup window when the seconds bound is violated.

## 94.0.9 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.9.md): Distinguish a proxy probe range error from a network timeout.

## 94.0.10 - 2026-12-22

- [Change / config-issues](docs/RELEASE-94.0.10.md): Differentiate an invalid schema type from a newer schema revision.

## 95.0.1 - 2026-12-22

- [Change / argument-preview](docs/RELEASE-95.0.1.md): Show which Chromium settings would be injected without printing argv. Share an argument plan between offline checks and real process construction.

## 95.0.2 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.2.md): Expose an explicit empty list without reclassifying it as raw text.

## 95.0.3 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.3.md): Count empty argv items separately from embedded spaces in raw text.

## 95.0.4 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.4.md): Count duplicate server options without exposing either endpoint.

## 95.0.5 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.5.md): Leave an explicit bypass alone while proposing the missing server switch.

## 95.0.6 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.6.md): Stop switch detection at a quoted terminator but retain the full argv count.

## 95.0.7 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.7.md): Explain disabled automatic injection even when the caller supplies options.

## 95.0.8 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.8.md): Require the exact end of a switch name rather than matching before a final newline.

## 95.0.9 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.9.md): Preserve mixed-case raw options and show the matching injection decision.

## 95.0.10 - 2026-12-22

- [Regression / argument-preview](docs/RELEASE-95.0.10.md): Block ambiguous previews and withhold partial plans for invalid files.

## 96.0.1 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.1.md): Identify conflicting and ineffective profile options. Flag repeated Chromium server assignments only once.

## 96.0.2 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.2.md): Flag competing bypass assignments in raw arguments.

## 96.0.3 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.3.md): Warn when a direct mode switch can override Chromium settings.

## 96.0.4 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.4.md): Report a competing PAC switch without returning its contents.

## 96.0.5 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.5.md): Detect an explicit proxy auto detection option ahead of the delimiter.

## 96.0.6 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.6.md): Identify an unused remote permission when automatic discovery is selected.

## 96.0.7 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.7.md): Call out inactive file bypass rules when Chromium injection is disabled.

## 96.0.8 - 2026-12-22

- [Change / profile-warnings](docs/RELEASE-96.0.8.md): Report when an argv bypass replaces the file setting.

## 96.0.9 - 2026-12-22

- [Regression / profile-warnings](docs/RELEASE-96.0.9.md): Keep a stable list order for independent policy warnings.

## 96.0.10 - 2026-12-22

- [Regression / profile-warnings](docs/RELEASE-96.0.10.md): Treat lookalikes and text after the option terminator as data.

## 97.0.1 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.1.md): Explain how to correct invalid profiles. Recommend a real file rather than a folder or missing path.

## 97.0.2 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.2.md): Explain file access, encoding and size constraints separately.

## 97.0.3 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.3.md): Show a minimal object example when the JSON root is wrong.

## 97.0.4 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.4.md): Describe the accepted JSON grammar after a syntax failure.

## 97.0.5 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.5.md): Explain the difference between unknown keys and duplicate keys.

## 97.0.6 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.6.md): Identify the supported schema without copying a submitted value.

## 97.0.7 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.7.md): Guide callers toward a single argv representation.

## 97.0.8 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.8.md): State the right timeout bounds and units without suggesting network retries.

## 97.0.9 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.9.md): Distinguish endpoint syntax from a CONNECT target.

## 97.0.10 - 2026-12-22

- [Change / configuration-guidance](docs/RELEASE-97.0.10.md): Explain separator and character rules for a Chromium bypass list.

## 98.0.1 - 2026-12-22

- [Fix / bypass-environment](docs/RELEASE-98.0.1.md): Fix unsafe control characters in inherited bypass entries. Do not turn a newline-terminated wildcard into an active bypass.

## 98.0.2 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.2.md): Skip an embedded NUL without dropping adjacent usable tokens.

## 98.0.3 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.3.md): Allow tab padding while excluding tabs inside a hostname.

## 98.0.4 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.4.md): Filter Unicode line separators before Trim can discard them.

## 98.0.5 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.5.md): Ignore an empty input set and strings with separators only.

## 98.0.6 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.6.md): Preserve scoped hosts, network masks and IPv6 without parsing them as URLs.

## 98.0.7 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.7.md): Retain the original order and case before the deterministic merge.

## 98.0.8 - 2026-12-22

- [Regression / bypass-environment](docs/RELEASE-98.0.8.md): Translate the Windows local marker only for registry data.

## 98.0.9 - 2026-12-22

- [Change / bypass-environment](docs/RELEASE-98.0.9.md): Keep inherited settings usable if the Windows registry cannot be read.

## 98.0.10 - 2026-12-22

- [Change / bypass-environment](docs/RELEASE-98.0.10.md): Reject a non-string registry override rather than joining arbitrary values.

## 99.0.1 - 2026-12-22

- [Change / bypass-summary](docs/RELEASE-99.0.1.md): Report broad NO_PROXY settings without listing private domains. Count loopback defaults separately from the two optional sources.

## 99.0.2 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.2.md): Detect a literal inherited wildcard as a broad bypass indication.

## 99.0.3 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.3.md): Avoid confusing wildcard subdomains with a universal bypass.

## 99.0.4 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.4.md): Deduplicate Windows and environment tokens only after reporting their own totals.

## 99.0.5 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.5.md): Keep private addresses out of the summary serialization.

## 99.0.6 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.6.md): Keep the merged text independent of source order and spelling.

## 99.0.7 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.7.md): Read the registry once per summary even when values are repeated.

## 99.0.8 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.8.md): Count only valid inherited entries after filtering control characters.

## 99.0.9 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.9.md): Check the existing status fields against the new source summary.

## 99.0.10 - 2026-12-22

- [Regression / bypass-summary](docs/RELEASE-99.0.10.md): Preserve the parent environment across the summary and text paths.

## 100.0.1 - 2026-12-22

- [Change / additional-no-proxy](docs/RELEASE-100.0.1.md): Add profile-specific bypass rules to the child environment. Apply extra profile rules without replacing loopback or inherited Windows rules.

## 100.0.2 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.2.md): Keep default and legacy files opt-in for additional bypass rules.

## 100.0.3 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.3.md): Normalize duplicate profile domains and mixed separators deterministically.

## 100.0.4 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.4.md): Accept network notation and explicit IPv6 ports without URI conversion.

## 100.0.5 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.5.md): Reject null, numeric and boolean bypass fields instead of converting them to text.

## 100.0.6 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.6.md): Reject credentials, full URLs and control characters before activation.

## 100.0.7 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.7.md): Disallow whitespace inside a bypass rule or lists with no usable entries.

## 100.0.8 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.8.md): Limit the profile contribution before parsing large lists.

## 100.0.9 - 2026-12-22

- [Regression / additional-no-proxy](docs/RELEASE-100.0.9.md): Keep environment bypass settings out of the Chromium argument list.

## 100.0.10 - 2026-12-22

- [Change / additional-no-proxy](docs/RELEASE-100.0.10.md): Report only the configured token count and a broad bypass warning offline.

## 101.0.1 - 2026-12-22

- [Change / bypass-overrides](docs/RELEASE-101.0.1.md): Support per-launch NO_PROXY additions and explicit clearing. Use the file rules when neither command line supplies a replacement.

## 101.0.2 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.2.md): Apply a one-shot list instead of appending to the profile list.

## 101.0.3 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.3.md): Allow an empty CLI value to clear only the profile contribution.

## 101.0.4 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.4.md): Ignore a profile entirely on request while accepting a per-launch addition.

## 101.0.5 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.5.md): Exclude transient routing switches from an offline file assessment.

## 101.0.6 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.6.md): Keep an invalid bypass from starting discovery or exposing its text.

## 101.0.7 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.7.md): Reject invalid launcher additions before even checking an explicit executable.

## 101.0.8 - 2026-12-22

- [Change / bypass-overrides](docs/RELEASE-101.0.8.md): Show an effective count in validate-only mode against an actual loopback proxy.

## 101.0.9 - 2026-12-22

- [Change / bypass-overrides](docs/RELEASE-101.0.9.md): Do not reinterpret a bad file as valid when the CLI hides its problematic setting.

## 101.0.10 - 2026-12-22

- [Regression / bypass-overrides](docs/RELEASE-101.0.10.md): Prove that transient changes do not rewrite the underlying JSON profile.

## 102.0.1 - 2026-12-22

- [Fix / candidate-merge](docs/RELEASE-102.0.1.md): Fix candidate metadata leaking across independent discovery calls. Merge evidence without rewriting a shared input candidate.

## 102.0.2 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.2.md): Prevent mutable output arrays from feeding back into an inventory snapshot.

## 102.0.3 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.3.md): Keep independent reports free from previously observed sources.

## 102.0.4 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.4.md): Preserve compound observations once each in first-seen order.

## 102.0.5 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.5.md): Treat absent candidates and blank provenance as missing evidence.

## 102.0.6 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.6.md): Canonicalize compressed and expanded IPv6 references into one entry.

## 102.0.7 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.7.md): Keep different transport schemes at one address distinct.

## 102.0.8 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.8.md): Do not reorder interleaved candidate evidence by port or source name.

## 102.0.9 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.9.md): Preserve caller metadata on the first occurrence without aliasing its label array.

## 102.0.10 - 2026-12-22

- [Regression / candidate-merge](docs/RELEASE-102.0.10.md): Keep repeated source batches idempotent for a large inventory.

## 103.0.1 - 2026-12-22

- [Fix / windows-inventory](docs/RELEASE-103.0.1.md): Fix disabled and malformed Windows proxy settings participating in discovery. Interpret the string zero as disabled rather than truthy.

## 103.0.2 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.2.md): Recognize enabled boolean, DWORD and textual registry representations.

## 103.0.3 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.3.md): Fail closed on null, unknown and composite enable flags.

## 103.0.4 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.4.md): Keep compatibility with a snapshot that has no ProxyEnable property.

## 103.0.5 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.5.md): Do not coerce a registry multi-string into a single proxy URL.

## 103.0.6 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.6.md): Retain valid local items after malformed, remote or unsupported sections.

## 103.0.7 - 2026-12-22

- [Change / windows-inventory](docs/RELEASE-103.0.7.md): Allow spaces around a protocol assignment without relaxing URL syntax.

## 103.0.8 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.8.md): Prefer an explicitly typed endpoint over the Windows protocol label.

## 103.0.9 - 2026-12-22

- [Change / windows-inventory](docs/RELEASE-103.0.9.md): Reject Unicode separator characters before trimming a Windows list part.

## 103.0.10 - 2026-12-22

- [Regression / windows-inventory](docs/RELEASE-103.0.10.md): Do not print a registry exception or turn it into a candidate.

## 104.0.1 - 2026-12-22

- [Change / clash-settings](docs/RELEASE-104.0.1.md): Read unambiguous Clash listener definitions across line-ending formats. Do not select a stale duplicate port when another listener key remains usable.

## 104.0.2 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.2.md): Support CR-only runtime files without treating a comment as the next line.

## 104.0.3 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.3.md): Keep mixed, HTTP and SOCKS priority independent of input order.

## 104.0.4 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.4.md): Read quoted decimal values followed by a separated YAML comment.

## 104.0.5 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.5.md): Skip numeric-looking strings with an attached fragment.

## 104.0.6 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.6.md): Ignore nested endpoints, mapping-like comments and unrelated port keys.

## 104.0.7 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.7.md): Refuse a second YAML document rather than mixing listener settings.

## 104.0.8 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.8.md): Respect an explicit end marker and allow comments before a document header.

## 104.0.9 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.9.md): Ignore disabled and out-of-range settings without falling back to text extraction.

## 104.0.10 - 2026-12-22

- [Regression / clash-settings](docs/RELEASE-104.0.10.md): Isolate unreadable runtime files and preserve the filename of a later success.

## 105.0.1 - 2026-12-22

- [Fix / listener-input](docs/RELEASE-105.0.1.md): Fix one malformed TCP record discarding an entire listener snapshot. Keep valid neighbors when a TCP row lacks required properties.

## 105.0.2 - 2026-12-22

- [Regression / listener-input](docs/RELEASE-105.0.2.md): Skip malformed owner fields without coercing them to system PIDs.

## 105.0.3 - 2026-12-22

- [Regression / listener-input](docs/RELEASE-105.0.3.md): Filter each requested port only after parsing it as an integer.

## 105.0.4 - 2026-12-22

- [Regression / listener-input](docs/RELEASE-105.0.4.md): Normalize IPv4-mapped loopback and wildcard addresses consistently.

## 105.0.5 - 2026-12-22

- [Change / listener-input](docs/RELEASE-105.0.5.md): Reject abbreviated all-numeric local addresses in listener snapshots.

## 105.0.6 - 2026-12-22

- [Change / listener-input](docs/RELEASE-105.0.6.md): Require unambiguous IPv4 notation in raw netstat output as well.

## 105.0.7 - 2026-12-22

- [Change / listener-input](docs/RELEASE-105.0.7.md): Refuse a netstat record assembled from multiple output lines.

## 105.0.8 - 2026-12-22

- [Regression / listener-input](docs/RELEASE-105.0.8.md): Skip inaccessible CIM fields without discarding a later valid observation.

## 105.0.9 - 2026-12-22

- [Regression / listener-input](docs/RELEASE-105.0.9.md): Avoid looking up an unrelated port when candidates share an address.

## 105.0.10 - 2026-12-22

- [Change / listener-input](docs/RELEASE-105.0.10.md): Reject invalid port filters before querying Windows.

## 106.0.1 - 2026-12-22

- [Fix / owner-evidence](docs/RELEASE-106.0.1.md): Fix process lookup failures obscuring later candidates. Convert a failed process query to negative evidence rather than aborting discovery.

## 106.0.2 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.2.md): Ignore invalid system IDs before issuing process queries.

## 106.0.3 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.3.md): Distinguish a process that disappeared from an ambiguous result set.

## 106.0.4 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.4.md): Refuse a process record belonging to a different PID.

## 106.0.5 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.5.md): Treat missing or malformed process names as unavailable.

## 106.0.6 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.6.md): Reject a namesake library or script masquerading as an executable basename.

## 106.0.7 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.7.md): Reject relative, control-bearing and non-text process path observations.

## 106.0.8 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.8.md): Keep unreadable executable paths distinguishable from confirmed matches.

## 106.0.9 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.9.md): Verify matching absolute executable paths with spaces and Windows casing.

## 106.0.10 - 2026-12-22

- [Regression / owner-evidence](docs/RELEASE-106.0.10.md): Omit unrelated program paths from rejected process evidence.

## 107.0.1 - 2026-12-22

- [Change / source-selection](docs/RELEASE-107.0.1.md): Let users select a single source for automatic discovery. Read only inherited proxy endpoints when the environment is selected.

## 107.0.2 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.2.md): Use registry discovery without inspecting application runtime files.

## 107.0.3 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.3.md): Select only supported Clash settings and skip listener enumeration.

## 107.0.4 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.4.md): Permit active listener discovery independently of saved settings.

## 107.0.5 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.5.md): Keep the default source order stable across all four providers.

## 107.0.6 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.6.md): Reject unknown or empty source filters without querying providers.

## 107.0.7 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.7.md): Cache one process observation for multiple ports only within an active scan.

## 107.0.8 - 2026-12-22

- [Regression / source-selection](docs/RELEASE-107.0.8.md): Do not invent multiple Windows source labels for one case-insensitive variable.

## 107.0.9 - 2026-12-22

- [Change / source-selection](docs/RELEASE-107.0.9.md): Share the requested source with automatic resolution and its discovery report.

## 107.0.10 - 2026-12-22

- [Change / source-selection](docs/RELEASE-107.0.10.md): Expose the same source switch on the start and status commands.

## 108.0.1 - 2026-12-22

- [Fix / selection-cap](docs/RELEASE-108.0.1.md): Fix discovery limits applying to reports but not automatic selection. Stop before a working candidate outside the configured prefix.

## 108.0.2 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.2.md): Allow a match on the last available candidate within the bound.

## 108.0.3 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.3.md): Report no truncation for an exhausted set exactly equal to the bound.

## 108.0.4 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.4.md): Count zero attempts when no provider supplied a candidate.

## 108.0.5 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.5.md): Preserve the total discovered count when selection stops at the cap.

## 108.0.6 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.6.md): Reuse an early success and visit the rest of a requested report only once.

## 108.0.7 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.7.md): Do not enumerate the rest of an allowed prefix after a success without a report.

## 108.0.8 - 2026-12-22

- [Regression / selection-cap](docs/RELEASE-108.0.8.md): Exclude explicit endpoint validation from automatic selection counters.

## 108.0.9 - 2026-12-22

- [Change / selection-cap](docs/RELEASE-108.0.9.md): Expose an actionable reason for a truncated unsuccessful search.

## 108.0.10 - 2026-12-22

- [Change / selection-cap](docs/RELEASE-108.0.10.md): Give launcher and status the same validated discovery cap and report selection counts.

## 109.0.1 - 2026-12-22

- [Change / report-budget](docs/RELEASE-109.0.1.md): Limit the time spent scheduling discovery report probes. Cap each report step by both the remaining time and the per-probe timeout.

## 109.0.2 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.2.md): Leave a zero total budget disabled even after a long enumeration.

## 109.0.3 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.3.md): Use the exact minimum probe size instead of rounding up a shorter interval.

## 109.0.4 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.4.md): Stop before the first listener lookup after budget exhaustion.

## 109.0.5 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.5.md): Keep attempts and rejected totals distinct from omitted candidates.

## 109.0.6 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.6.md): Record the actual per-attempt allowance in the report.

## 109.0.7 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.7.md): Reuse a previous observation even after time runs out for new work.

## 109.0.8 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.8.md): Distinguish a count cap from a time cutoff in report metadata.

## 109.0.9 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.9.md): Keep ordinals contiguous when only a subset has prior evidence.

## 109.0.10 - 2026-12-22

- [Regression / report-budget](docs/RELEASE-109.0.10.md): Reject unsupported scheduling intervals without starting discovery.

## 110.0.1 - 2026-12-22

- [Change / selection-budget](docs/RELEASE-110.0.1.md): Share a scheduling deadline between Auto selection and its optional report. Do not start a candidate after inventory consumes the entire scheduling allowance.

## 110.0.2 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.2.md): Shorten a later selection attempt instead of resetting the entire timeout.

## 110.0.3 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.3.md): Keep a successful selection if the optional report runs out of time.

## 110.0.4 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.4.md): Pass one monotonic clock through selection and report generation.

## 110.0.5 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.5.md): Prefer the candidate limit if no further attempt was permitted anyway.

## 110.0.6 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.6.md): Retain the explicit proxy timeout when automatic discovery is not requested.

## 110.0.7 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.7.md): Start a separate discovery budget after validating an explicit endpoint.

## 110.0.8 - 2026-12-22

- [Regression / selection-budget](docs/RELEASE-110.0.8.md): Avoid mislabeling a completed unsuccessful scan as a scheduling timeout.

## 110.0.9 - 2026-12-22

- [Change / selection-budget](docs/RELEASE-110.0.9.md): Make budgeting available consistently to both command-line tools.

## 110.0.10 - 2026-12-22

- [Change / selection-budget](docs/RELEASE-110.0.10.md): Expose the requested budget and no false timeout before a probe can start.

## 111.0.1 - 2026-12-22

- [Change / owner-path-policy](docs/RELEASE-111.0.1.md): Offer stricter local selection that requires matching process paths. Stop before probing a name-only listener when a path is required.

## 111.0.2 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.2.md): Retain compatibility with unavailable paths under the default policy.

## 111.0.3 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.3.md): Do not skip the protocol check for an executable with a matching basename.

## 111.0.4 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.4.md): Keep owner mismatches distinct from an unavailable path.

## 111.0.5 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.5.md): Keep unrecognized executables out of strict and default automatic selection.

## 111.0.6 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.6.md): Reuse negative strict evidence instead of rerunning a more permissive check.

## 111.0.7 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.7.md): Refuse to combine a required local owner with protocol-only explicit mode.

## 111.0.8 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.8.md): Reject inconsistent owner policies on direct discovery reports.

## 111.0.9 - 2026-12-22

- [Regression / owner-path-policy](docs/RELEASE-111.0.9.md): Use the strict policy on previously unchecked report entries too.

## 111.0.10 - 2026-12-22

- [Change / owner-path-policy](docs/RELEASE-111.0.10.md): Expose policy conflicts through both user-facing JSON commands.

## 112.0.1 - 2026-12-22

- [Fix / discovery-coverage](docs/RELEASE-112.0.1.md): Fix the compatibility of bounded rejection totals and expose inventory coverage. Restore the bounded report contract and distinguish complete rejection from partial rejection.

## 112.0.2 - 2026-12-22

- [Regression / discovery-coverage](docs/RELEASE-112.0.2.md): Report full rejection only after visiting the whole inventory.

## 112.0.3 - 2026-12-22

- [Regression / discovery-coverage](docs/RELEASE-112.0.3.md): Do not turn an empty inventory into a rejection.

## 112.0.4 - 2026-12-22

- [Change / discovery-coverage](docs/RELEASE-112.0.4.md): Expose whether enumeration and all permitted attempts completed.

## 112.0.5 - 2026-12-22

- [Change / discovery-coverage](docs/RELEASE-112.0.5.md): Separate provider failures from a successful empty query.

## 112.0.6 - 2026-12-22

- [Change / discovery-coverage](docs/RELEASE-112.0.6.md): Count already observed and newly checked endpoints independently.

## 112.0.7 - 2026-12-22

- [Change / discovery-coverage](docs/RELEASE-112.0.7.md): Attribute omitted endpoints to both the time and count constraints.

## 112.0.8 - 2026-12-22

- [Change / discovery-coverage](docs/RELEASE-112.0.8.md): Summarize listener rejection reasons not covered by protocol status counts.

## 112.0.9 - 2026-12-22

- [Regression / discovery-coverage](docs/RELEASE-112.0.9.md): Preserve coverage and attempted ordinals after JSON conversion.

## 112.0.10 - 2026-12-22

- [Regression / discovery-coverage](docs/RELEASE-112.0.10.md): Do not claim complete rejection when a reused candidate was accepted.

## 113.0.1 - 2026-12-22

- [Fix / http-status](docs/RELEASE-113.0.1.md): Fix HTTP CONNECT response classification and status-line parsing. Reject NUL and DEL in otherwise successful reason phrases.

## 113.0.2 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.2.md): Read a numeric status from a legacy proxy with no phrase.

## 113.0.3 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.3.md): Allow compatibility tabs without accepting status text as a number.

## 113.0.4 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.4.md): Exclude non-HTTP protocols and unsupported major versions.

## 113.0.5 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.5.md): Require exactly three ASCII status digits.

## 113.0.6 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.6.md): Reject invalid status classes and attached punctuation.

## 113.0.7 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.7.md): Do not search for a success line inside another response.

## 113.0.8 - 2026-12-22

- [Change / http-status](docs/RELEASE-113.0.8.md): Treat successful non-200 CONNECT replies as tunnel acknowledgements.

## 113.0.9 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.9.md): Exercise the upper boundary of the CONNECT success class on loopback.

## 113.0.10 - 2026-12-22

- [Regression / http-status](docs/RELEASE-113.0.10.md): Never follow redirects or report a 3xx tunnel as connected.

## 114.0.1 - 2026-12-22

- [Fix / http-head](docs/RELEASE-114.0.1.md): Fix truncated CONNECT replies being accepted after only a status line. Treat EOF after a success line as incomplete rather than a tunnel.

## 114.0.2 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.2.md): Distinguish an empty transport reply from partial header bytes.

## 114.0.3 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.3.md): Count complete fields without retaining response values.

## 114.0.4 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.4.md): Do not interpret data following a successful tunnel boundary as headers.

## 114.0.5 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.5.md): Accept a complete head using the exact permitted number of bytes.

## 114.0.6 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.6.md): Count both line terminator bytes against the status cap.

## 114.0.7 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.7.md): Reject bare line feeds in either the status or field section.

## 114.0.8 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.8.md): Find a field terminator when CR and LF straddle a read boundary.

## 114.0.9 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.9.md): Reject a head which reaches the aggregate cap without a blank line.

## 114.0.10 - 2026-12-22

- [Regression / http-head](docs/RELEASE-114.0.10.md): Complete a fragmented header exchange with one real loopback request.

## 115.0.1 - 2026-12-22

- [Change / http-interim](docs/RELEASE-115.0.1.md): Process provisional HTTP responses before a final CONNECT reply. Read a coalesced interim and final reply without losing buffered bytes.

## 115.0.2 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.2.md): Reset field counters between interim and final responses.

## 115.0.3 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.3.md): Allow different informational codes without assuming a successful final result.

## 115.0.4 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.4.md): Never treat a switching-protocols reply as an interim tunnel success.

## 115.0.5 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.5.md): Reject an informational-only stream before it can be mistaken for a final response.

## 115.0.6 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.6.md): Apply the header limit to all interim and final bytes together.

## 115.0.7 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.7.md): Enforce a bounded interim response count independently of header sizes.

## 115.0.8 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.8.md): Require each interim status line to stand on its own before accepting a final reply.

## 115.0.9 - 2026-12-22

- [Regression / http-interim](docs/RELEASE-115.0.9.md): Carry a partially read final status across a multi-kilobyte interim response.

## 115.0.10 - 2026-12-22

- [Change / http-interim](docs/RELEASE-115.0.10.md): Return the final authentication verdict from a real multi-response proxy exchange.

## 116.0.1 - 2026-12-22

- [Change / http-fields](docs/RELEASE-116.0.1.md): Validate response field boundaries without logging proxy headers. Reject whitespace before a field name separator.

## 116.0.2 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.2.md): Require a field name rather than an empty prefix.

## 116.0.3 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.3.md): Accept empty field values in a complete head.

## 116.0.4 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.4.md): Handle horizontal tabs and colons inside a field value.

## 116.0.5 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.5.md): Permit token punctuation without treating it as pattern syntax.

## 116.0.6 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.6.md): Reject obsolete folded header continuations.

## 116.0.7 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.7.md): Do not accept a control byte embedded in a header value.

## 116.0.8 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.8.md): Prevent a second status line from masquerading as a response field.

## 116.0.9 - 2026-12-22

- [Change / http-fields](docs/RELEASE-116.0.9.md): Bound work on a response carrying many tiny fields.

## 116.0.10 - 2026-12-22

- [Regression / http-fields](docs/RELEASE-116.0.10.md): Classify invalid fields separately from a truncated reply on a live fixture.

## 117.0.1 - 2026-12-22

- [Change / socks-method](docs/RELEASE-117.0.1.md): Explain SOCKS5 greeting results without attempting authentication. Separate no acceptable method from a generic SOCKS refusal.

## 117.0.2 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.2.md): Check the reply version before interpreting a method byte.

## 117.0.3 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.3.md): Distinguish an unoffered GSSAPI method from a password requirement.

## 117.0.4 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.4.md): Keep the existing authentication-required code without attempting login.

## 117.0.5 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.5.md): Classify a private unoffered method without echoing response data.

## 117.0.6 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.6.md): Mark a short greeting incomplete instead of treating it as an authentication response.

## 117.0.7 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.7.md): Accept the offered no-auth method and stop before a SOCKS destination request.

## 117.0.8 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.8.md): Retain remote-DNS transport identity when checking a fragmented greeting.

## 117.0.9 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.9.md): Require a complete two-byte pair when interpreting a method selection.

## 117.0.10 - 2026-12-22

- [Regression / socks-method](docs/RELEASE-117.0.10.md): Cover the entire SOCKS method range without network or credentials.

## 118.0.1 - 2026-12-22

- [Change / probe-phases](docs/RELEASE-118.0.1.md): Make transport failures and the limits of successful probes explicit. Expose HTTP success as a CONNECT acknowledgement, not end-to-end app health.

## 118.0.2 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.2.md): Keep SOCKS method selection distinct from a destination tunnel.

## 118.0.3 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.3.md): Mark a failed HTTPS proxy negotiation as TLS, not a destination refusal.

## 118.0.4 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.4.md): Identify a rejected SOCKS selection as a completed greeting exchange.

## 118.0.5 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.5.md): Keep status-based refusals at the HTTP phase with no raw response fields.

## 118.0.6 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.6.md): Mark a missing reply as an attempted exchange without claiming a status code.

## 118.0.7 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.7.md): Separate a refused TCP socket from protocol negotiation failures.

## 118.0.8 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.8.md): Use one monotonic elapsed time when response delivery exceeds the probe timeout.

## 118.0.9 - 2026-12-22

- [Change / probe-phases](docs/RELEASE-118.0.9.md): Preserve only counts for a successful header section containing private metadata.

## 118.0.10 - 2026-12-22

- [Regression / probe-phases](docs/RELEASE-118.0.10.md): Do not supply HTTP measurements for a successful SOCKS exchange.

## 119.0.1 - 2026-12-22

- [Change / probe-reporting](docs/RELEASE-119.0.1.md): Carry transport scope and timing through status, reports and validation output. Show greeting scope in runtime status instead of implying destination reachability.

## 119.0.2 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.2.md): Report the SOCKS method decision on a rejected protocol-only endpoint.

## 119.0.3 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.3.md): Keep a failed HTTPS negotiation distinguishable from a rejected CONNECT request.

## 119.0.4 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.4.md): Surface an HTTP refusal without reporting a selected proxy.

## 119.0.5 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.5.md): Propagate a received informational count and final header size into JSON status.

## 119.0.6 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.6.md): Keep probe evidence absent when validation stops before TCP.

## 119.0.7 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.7.md): Show a null probe summary for listeners without a verified owner.

## 119.0.8 - 2026-12-22

- [Change / probe-reporting](docs/RELEASE-119.0.8.md): Include per-attempt measurement data without a second handshake.

## 119.0.9 - 2026-12-22

- [Regression / probe-reporting](docs/RELEASE-119.0.9.md): Keep internal error messages outside the allowlisted observation summary.

## 119.0.10 - 2026-12-22

- [Change / probe-reporting](docs/RELEASE-119.0.10.md): Deliver a consistent summary on validate-only launcher output.

## 120.0.1 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.1.md): Explain HTTP CONNECT outcomes without exposing gateway messages. Expose a disposition for successful responses and proxy authentication refusals.

## 120.0.2 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.2.md): Keep protocol upgrades distinct from a tunnel acknowledgement.

## 120.0.3 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.3.md): Recognize redirect responses without making a second request.

## 120.0.4 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.4.md): Differentiate a policy refusal from missing proxy authentication.

## 120.0.5 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.5.md): Identify method rejection or missing gateway support.

## 120.0.6 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.6.md): Separate destination or gateway timeout responses from a local stopwatch timeout.

## 120.0.7 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.7.md): Recognize rate limiting without adding hidden retries.

## 120.0.8 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.8.md): Report a bad gateway separately from a TCP socket failure.

## 120.0.9 - 2026-12-22

- [Change / connect-disposition](docs/RELEASE-120.0.9.md): Surface temporary service unavailability without assuming a retry time.

## 120.0.10 - 2026-12-22

- [Regression / connect-disposition](docs/RELEASE-120.0.10.md): Preserve unknown rejection statuses and avoid HTTP labels on SOCKS observations.

## 121.0.1 - 2026-12-22

- [Fix / error-precedence](docs/RELEASE-121.0.1.md): Fix launcher issues being classified as unrelated proxy failures. Prioritize application lookup over timeout words in a path.

## 121.0.2 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.2.md): Distinguish an invalid executable path from an absent installation.

## 121.0.3 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.3.md): Identify a running application without suggesting that the proxy failed.

## 121.0.4 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.4.md): Classify an early child exit independently from startup timing.

## 121.0.5 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.5.md): Distinguish the startup window timeout from the protocol deadline.

## 121.0.6 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.6.md): Interpret known protocol codes before free-text failure detail.

## 121.0.7 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.7.md): Do not classify an unrelated substring as an SSL or timeout event.

## 121.0.8 - 2026-12-22

- [Regression / error-precedence](docs/RELEASE-121.0.8.md): Prevent server-provided text from changing the failure class of an unknown status.

## 121.0.9 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.9.md): Handle the raw argument conflict consistently with the CLI conflict.

## 121.0.10 - 2026-12-22

- [Change / error-precedence](docs/RELEASE-121.0.10.md): Return application error codes in status without conflating skipped checks.

## 122.0.1 - 2026-12-22

- [Fix / diagnostic-endpoint](docs/RELEASE-122.0.1.md): Fix ambiguous diagnostic endpoint authorities before URI normalization. Require an explicit port to contain digits rather than accepting an empty colon.

## 122.0.2 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.2.md): Disallow shortened numeric authorities before URI normalization.

## 122.0.3 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.3.md): Reject an IPv6 zone suffix that would be lost in the diagnostic authority.

## 122.0.4 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.4.md): Do not turn an encoded or ambiguous hostname into a curl destination.

## 122.0.5 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.5.md): Reject empty and non-empty user information in the raw authority.

## 122.0.6 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.6.md): Apply a finite length before preparing the curl stdin payload.

## 122.0.7 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.7.md): Disallow line and paragraph separators inside a request URL.

## 122.0.8 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.8.md): Keep user-like text outside the authority as ordinary URL components.

## 122.0.9 - 2026-12-22

- [Change / diagnostic-endpoint](docs/RELEASE-122.0.9.md): Preserve ports and brackets on valid IPv6 diagnostic endpoints.

## 122.0.10 - 2026-12-22

- [Regression / diagnostic-endpoint](docs/RELEASE-122.0.10.md): Accept case-insensitive HTTPS with percent-encoded path data.

## 123.0.1 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.1.md): Explain curl failures without publishing stderr or response bodies. Differentiate a successful transfer from absent or malformed HTTP evidence.

## 123.0.2 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.2.md): Explain unsupported protocol, curl initialization and URL format errors.

## 123.0.3 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.3.md): Distinguish a failed proxy lookup from destination DNS resolution.

## 123.0.4 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.4.md): Separate a connection failure from an empty HTTP reply.

## 123.0.5 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.5.md): Use transport completion rather than a partial HTTP response as success.

## 123.0.6 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.6.md): Differentiate curl timing out from the parent process watchdog.

## 123.0.7 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.7.md): Separate TLS negotiation failures from certificate verification failures.

## 123.0.8 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.8.md): Report failed send and receive operations separately.

## 123.0.9 - 2026-12-22

- [Change / curl-results](docs/RELEASE-123.0.9.md): Explain proxy negotiation failures without including curl stderr.

## 123.0.10 - 2026-12-22

- [Regression / curl-results](docs/RELEASE-123.0.10.md): Keep an unknown curl exit code numeric while retaining a stable category.

## 124.0.1 - 2026-12-22

- [Fix / route-verdict](docs/RELEASE-124.0.1.md): Fix skipped diagnostic routes being counted as failed network requests. Represent a missing verified proxy as skipped rather than failed.

## 124.0.2 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.2.md): Do not blame an unavailable proxy for a failed direct request.

## 124.0.3 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.3.md): Recognize direct reachability even when a proxy was not attempted.

## 124.0.4 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.4.md): Keep an all-skipped comparison distinct from two failed transfers.

## 124.0.5 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.5.md): Handle a failed proxied transfer without assuming a direct request.

## 124.0.6 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.6.md): Recognize a reachable proxied route when direct testing is disabled.

## 124.0.7 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.7.md): Call both routes failed only when both were actually attempted.

## 124.0.8 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.8.md): Avoid diagnosing a policy block from a failed direct exchange alone.

## 124.0.9 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.9.md): Keep an explicit proxy failure visible when the direct path works.

## 124.0.10 - 2026-12-22

- [Regression / route-verdict](docs/RELEASE-124.0.10.md): Report both routes reachable even when the server returns HTTP errors.

## 125.0.1 - 2026-12-22

- [Change / diagnostic-routes](docs/RELEASE-125.0.1.md): Let users test only a direct or only a proxied endpoint route. Add an explicit no-direct diagnostic route even when proxy selection fails.

## 125.0.2 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.2.md): Reject an unsupported diagnostic route before selection.

## 125.0.3 - 2026-12-22

- [Change / diagnostic-routes](docs/RELEASE-125.0.3.md): Do not lose proxy selection errors in a skipped route result.

## 125.0.4 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.4.md): Keep plain-text output explicit when neither endpoint request could run.

## 125.0.5 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.5.md): Use a canonical route label regardless of argument casing.

## 125.0.6 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.6.md): Prove the direct-only path makes no handshake or proxy request.

## 125.0.7 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.7.md): Prove a proxy-only exchange never contacts the endpoint directly.

## 125.0.8 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.8.md): Confirm zero endpoint traffic after a failed proxy-only selection.

## 125.0.9 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.9.md): Preserve a skipped verdict in default comparison mode without an available proxy.

## 125.0.10 - 2026-12-22

- [Regression / diagnostic-routes](docs/RELEASE-125.0.10.md): Keep the two-route default and one validation handshake per invocation.

## 126.0.1 - 2026-12-22

- [Fix / process-snapshot](docs/RELEASE-126.0.1.md): Fix CIM process lookup failures hiding network diagnostics. Preserve a usable unavailable result when CIM is disabled.

## 126.0.2 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.2.md): Return an explicit skip state without ever contacting CIM.

## 126.0.3 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.3.md): Keep a successful empty inventory distinct from access denied.

## 126.0.4 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.4.md): Retain the child name and ID if the parent query fails.

## 126.0.5 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.5.md): Query the same parent only once for several matching workers.

## 126.0.6 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.6.md): Do not query a non-numeric parent identifier.

## 126.0.7 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.7.md): Recheck the literal language server prefix and deduplicate process IDs.

## 126.0.8 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.8.md): Set truncation only if another usable record was omitted.

## 126.0.9 - 2026-12-22

- [Regression / process-snapshot](docs/RELEASE-126.0.9.md): Exclude malformed process records while keeping later matches.

## 126.0.10 - 2026-12-22

- [Change / process-snapshot](docs/RELEASE-126.0.10.md): Expose an opt-out switch and process collection state in diagnostic JSON.

## 127.0.1 - 2026-12-22

- [Change / diagnostic-request](docs/RELEASE-127.0.1.md): Offer HEAD diagnostics alongside synthetic POST and verify curl request construction. Use the dedicated curl HEAD switch with no synthetic request body.

## 127.0.2 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.2.md): Keep the synthetic POST payload stable and free of user data.

## 127.0.3 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.3.md): Pass an actual empty proxy argument for a direct request.

## 127.0.4 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.4.md): Clear inherited bypass rules for an explicit IPv6 proxy.

## 127.0.5 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.5.md): Limit both methods to HTTPS without implicit redirects or a curl config file.

## 127.0.6 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.6.md): Omit fragments while preserving query encoding in the private stdin payload.

## 127.0.7 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.7.md): Recheck callers that supply a Uri object directly to the request builder.

## 127.0.8 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.8.md): Keep a percent-encoded line break inside a single curl configuration directive.

## 127.0.9 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.9.md): Validate request methods before invoking curl or discovering a proxy.

## 127.0.10 - 2026-12-22

- [Regression / diagnostic-request](docs/RELEASE-127.0.10.md): Exercise HEAD through the real Windows client without sending external traffic.

## 128.0.1 - 2026-12-22

- [Change / diagnostic-timing](docs/RELEASE-128.0.1.md): Retain other route results when the diagnostic client fails. Isolate an unavailable HTTP client from endpoint reachability verdicts.

## 128.0.2 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.2.md): Report a measured duration even when the client produced no status.

## 128.0.3 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.3.md): Keep client exceptions and credentials out of exported route JSON.

## 128.0.4 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.4.md): Keep skipped rows untimed rather than reporting instantaneous transfers.

## 128.0.5 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.5.md): Distinguish a timed-out transfer from an unavailable client.

## 128.0.6 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.6.md): Avoid labeling two unavailable clients as two failed network connections.

## 128.0.7 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.7.md): Preserve an HTTP response despite an unavailable second route.

## 128.0.8 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.8.md): Do not hide a successful proxy route if the direct client was unavailable.

## 128.0.9 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.9.md): Pass request timeout and method unchanged through the measurement layer.

## 128.0.10 - 2026-12-22

- [Regression / diagnostic-timing](docs/RELEASE-128.0.10.md): Include elapsed milliseconds in a real loopback route failure.

## 129.0.1 - 2026-12-22

- [Change / diagnostic-selection](docs/RELEASE-129.0.1.md): Choose the CONNECT target and reuse launcher discovery policy in diagnostics. Select the explicit HTTPS endpoint port without copying a request path.

## 129.0.2 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.2.md): Render implicit HTTPS ports and IPv6 authorities consistently.

## 129.0.3 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.3.md): Reject conflicting probe target choices before a connection.

## 129.0.4 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.4.md): Reject malformed custom probe targets without printing the supplied value.

## 129.0.5 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.5.md): Apply CLI discovery bounds at the diagnostic entry point too.

## 129.0.6 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.6.md): Do not allow protocol-only mode to silently override owner path requirements.

## 129.0.7 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.7.md): Keep the default handshake independent of a custom endpoint.

## 129.0.8 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.8.md): Verify the endpoint opt-in on the actual first and second CONNECT messages.

## 129.0.9 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.9.md): Preserve independently chosen preflight and request destinations.

## 129.0.10 - 2026-12-22

- [Regression / diagnostic-selection](docs/RELEASE-129.0.10.md): Avoid proxy probe metadata entirely in direct-only mode.

## 130.0.1 - 2026-12-22

- [Change / shareable-diagnostic](docs/RELEASE-130.0.1.md): Provide a shareable diagnostic summary without machine or endpoint identifiers. Exclude endpoint details, system metadata and unknown fields by construction.

## 130.0.2 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.2.md): Retain human-actionable failure codes rather than free-text details.

## 130.0.3 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.3.md): Preserve route order, HTTP evidence and skip reason codes.

## 130.0.4 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.4.md): Do not share newly added nested fields or mutable source rows.

## 130.0.5 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.5.md): Keep a null probe scope when the endpoint was never selected.

## 130.0.6 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.6.md): Carry zero or one diagnostic result as an array after JSON serialization.

## 130.0.7 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.7.md): Return JSON automatically and suppress endpoint identity in shareable mode.

## 130.0.8 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.8.md): Skip the process inventory entirely when sharing a diagnostic.

## 130.0.9 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.9.md): Keep the machine-readable full report available when sharing is not selected.

## 130.0.10 - 2026-12-22

- [Regression / shareable-diagnostic](docs/RELEASE-130.0.10.md): Verify a real failed TLS request remains useful without disclosing the local endpoint.

## 131.0.1 - 2026-12-22

- [Change / diagnostic-errors](docs/RELEASE-131.0.1.md): Return structured input errors from the JSON diagnostic command. Return parseable endpoint errors instead of a stack trace on JSON requests.

## 131.0.2 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.2.md): Keep user information and query text out of input diagnostics.

## 131.0.3 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.3.md): Report a zero request timeout as a settings problem rather than endpoint latency.

## 131.0.4 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.4.md): Enforce the upper request time limit before opening a connection.

## 131.0.5 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.5.md): Classify an under-budget preflight as a proxy timeout input error.

## 131.0.6 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.6.md): Classify an excessive probe timeout without calling discovery.

## 131.0.7 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.7.md): Preserve non-JSON terminating errors for interactive callers.

## 131.0.8 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.8.md): Use the same sanitized envelope for shareable error reports.

## 131.0.9 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.9.md): Accept timeout boundary values while retaining route skip information.

## 131.0.10 - 2026-12-22

- [Regression / diagnostic-errors](docs/RELEASE-131.0.10.md): Preserve a valid endpoint error contract when invoked through a separate Windows shell.

## 132.0.1 - 2026-12-22

- [Fix / executable-path](docs/RELEASE-132.0.1.md): Fix path disclosure and unsafe executable lookup in explicit app selection. Omit private directory names from missing executable errors.

## 132.0.2 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.2.md): Resolve a literal application path containing brackets and spaces.

## 132.0.3 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.3.md): Permit canonical Windows paths using either slash style.

## 132.0.4 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.4.md): Validate UNC structure without contacting a share.

## 132.0.5 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.5.md): Disable path traversal and ambiguous trailing dot or space segments.

## 132.0.6 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.6.md): Reject control characters before any provider call.

## 132.0.7 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.7.md): Reject command tails, alternate filenames and alternate data streams.

## 132.0.8 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.8.md): Require a file even when a directory is named Antigravity.exe.

## 132.0.9 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.9.md): Sanitize an access exception even under verbose lookup.

## 132.0.10 - 2026-12-22

- [Regression / executable-path](docs/RELEASE-132.0.10.md): Keep JSON launcher error output free of a supplied local path.

## 133.0.1 - 2026-12-22

- [Fix / app-discovery](docs/RELEASE-133.0.1.md): Fix missing installation roots and validate registered application paths. Handle an empty set of installation roots without building relative candidates.

## 133.0.2 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.2.md): Keep alternate user installation folders ahead of machine-wide choices.

## 133.0.3 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.3.md): Deduplicate platform aliases while preserving the first spelling.

## 133.0.4 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.4.md): Read quoted registry paths as data without calling a shell.

## 133.0.5 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.5.md): Reject registry command lines and values pointing to a different application.

## 133.0.6 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.6.md): Do not follow registry-supplied network paths during automatic lookup.

## 133.0.7 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.7.md): Continue to the last registry view after missing earlier registrations.

## 133.0.8 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.8.md): Skip nonexistent earlier files while keeping literal names in a later install.

## 133.0.9 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.9.md): Do not auto-select an unrelated file even if an inventory source returns it.

## 133.0.10 - 2026-12-22

- [Regression / app-discovery](docs/RELEASE-133.0.10.md): Keep explicit executable resolution independent of automatic search failures.

## 134.0.1 - 2026-12-22

- [Change / shortcut-directory](docs/RELEASE-134.0.1.md): Support non-desktop shortcut locations with literal Windows filename checks. Resolve a literal non-desktop directory and bracketed shortcut name.

## 134.0.2 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.2.md): Reject superscript DOS device aliases and composite extensions.

## 134.0.3 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.3.md): Protect against a device basename padded before its extension.

## 134.0.4 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.4.md): Handle a missing shortcut directory without creating it or printing its name.

## 134.0.5 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.5.md): Reject a file or a non-filesystem provider in place of the destination folder.

## 134.0.6 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.6.md): Reject empty visible basenames and overlong Windows leaf names.

## 134.0.7 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.7.md): Keep Windows separators and drive syntax out of the shortcut name.

## 134.0.8 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.8.md): Use the exact requested folder for metadata even if the shortcut is absent.

## 134.0.9 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.9.md): Preview a custom installation without creating files in the target folder.

## 134.0.10 - 2026-12-22

- [Regression / shortcut-directory](docs/RELEASE-134.0.10.md): Keep uninstall preview scoped to the same empty directory.

## 135.0.1 - 2026-12-22

- [Fix / backup-inventory](docs/RELEASE-135.0.1.md): Fix shortcut backup lists including unrelated files and missing previews. Treat brackets and regex punctuation in the shortcut name as literal characters.

## 135.0.2 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.2.md): Sort numbered backup slots numerically and keep the unnumbered one first.

## 135.0.3 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.3.md): Ignore unrelated backup extensions and temporary suffixes.

## 135.0.4 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.4.md): Match only canonical numeric slots within the actual allocator range.

## 135.0.5 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.5.md): Do not list a directory that happens to occupy a backup name.

## 135.0.6 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.6.md): Return the first unused slot without overwriting a later numbered backup.

## 135.0.7 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.7.md): Include hidden backups without changing their attributes.

## 135.0.8 - 2026-12-22

- [Change / backup-inventory](docs/RELEASE-135.0.8.md): Show retained backups in shortcut metadata even without the original link.

## 135.0.9 - 2026-12-22

- [Change / backup-inventory](docs/RELEASE-135.0.9.md): Report retained backups in JSON when removal has nothing to do.

## 135.0.10 - 2026-12-22

- [Regression / backup-inventory](docs/RELEASE-135.0.10.md): List existing backups on an owned shortcut removal preview without touching files.

## 136.0.1 - 2026-12-22

- [Change / install-preview](docs/RELEASE-136.0.1.md): Return verified creation and no-write preview results as JSON. Preview installation as a clean JSON document without touching the link.

## 136.0.2 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.2.md): Do not require an installed application when only previewing the default policy.

## 136.0.3 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.3.md): Verify a supplied app location during preview but do not include its path in the report.

## 136.0.4 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.4.md): Reject a missing explicit app even for a no-write preview.

## 136.0.5 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.5.md): Require an opt-in before replacing any existing shortcut.

## 136.0.6 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.6.md): Show a literal backup destination without creating it in preview.

## 136.0.7 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.7.md): Skip occupied backup slots in a replacement preview.

## 136.0.8 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.8.md): Reject a directory collision even with replacement explicitly selected.

## 136.0.9 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.9.md): Reopen and verify an isolated real shortcut without launching it.

## 136.0.10 - 2026-12-22

- [Regression / install-preview](docs/RELEASE-136.0.10.md): Check agreement between independent metadata inspection and the install result.

## 137.0.1 - 2026-12-22

- [Change / shortcut-identity](docs/RELEASE-137.0.1.md): Explain shortcut ownership without exposing command lines. Recognize an original automatic shortcut without requiring a pinned application.

## 137.0.2 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.2.md): Keep ownership recognition possible after the pinned app was uninstalled.

## 137.0.3 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.3.md): Report a different host executable separately from an argument mismatch.

## 137.0.4 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.4.md): Reject arbitrary unrelated command tails without publishing them.

## 137.0.5 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.5.md): Reject a noncanonical pinned path with traversal components.

## 137.0.6 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.6.md): Require canonical Windows quoting rather than trimming arbitrary quotation marks.

## 137.0.7 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.7.md): Treat an unreadable shortcut object as unowned.

## 137.0.8 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.8.md): Do not authorize an identical launcher filename from a different checkout.

## 137.0.9 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.9.md): Report an absent link separately from an unreadable one.

## 137.0.10 - 2026-12-22

- [Regression / shortcut-identity](docs/RELEASE-137.0.10.md): Read back a pinned shortcut without printing the application path.

## 138.0.1 - 2026-12-22

- [Change / staged-shortcut](docs/RELEASE-138.0.1.md): Verify a staged Windows shortcut before publishing it. Publish a new verified link with no leftover staging file.

## 138.0.2 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.2.md): Preserve the exact previous shortcut bytes under the reported backup path.

## 138.0.3 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.3.md): Do not inherit arguments or descriptions from a replaced shortcut.

## 138.0.4 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.4.md): Protect the original backup when replacing a second time.

## 138.0.5 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.5.md): Keep an unknown prior file recoverable even if it was not a readable shortcut.

## 138.0.6 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.6.md): Do not consume a backup name during a preview of a staged installation.

## 138.0.7 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.7.md): Keep a locked existing shortcut intact and remove only the staging file on failure.

## 138.0.8 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.8.md): Keep similarly named user files outside staging cleanup.

## 138.0.9 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.9.md): Install into a folder with brackets without touching a neighboring folder.

## 138.0.10 - 2026-12-22

- [Regression / staged-shortcut](docs/RELEASE-138.0.10.md): Leave an existing shortcut unchanged after a preparation error.

## 139.0.1 - 2026-12-22

- [Change / shortcut-archive](docs/RELEASE-139.0.1.md): Offer reversible removal of a verified project shortcut. Archive the actual link bytes instead of permanently removing them.

## 139.0.2 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.2.md): Preview an archive path without moving the owned shortcut.

## 139.0.3 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.3.md): Never overwrite an earlier backup during removal.

## 139.0.4 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.4.md): Leave an unrelated shortcut unchanged even when archiving was requested.

## 139.0.5 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.5.md): Report no action and no planned archive for an absent shortcut.

## 139.0.6 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.6.md): Allow an explicit restore into a free path and recheck ownership.

## 139.0.7 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.7.md): Reject a directory named like a shortcut before asking the shell to open it.

## 139.0.8 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.8.md): Make repeated archival removal idempotent and retain the first backup.

## 139.0.9 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.9.md): Keep the normal removal preview independent from archive mode.

## 139.0.10 - 2026-12-22

- [Regression / shortcut-archive](docs/RELEASE-139.0.10.md): Handle a literal shortcut with bracket characters during archive and listing.

## 140.0.1 - 2026-12-22

- [Change / startup-observation](docs/RELEASE-140.0.1.md): Use the launched process handle and a monotonic startup deadline. Observe the original process without reacquiring it by name or PID.

## 140.0.2 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.2.md): Distinguish an explicit no-window launch from a visible application.

## 140.0.3 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.3.md): Do not access the native window handle when the check is disabled.

## 140.0.4 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.4.md): Never treat an early exit as success even when a window check was skipped.

## 140.0.5 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.5.md): Prioritize an observed exit over a stale window handle.

## 140.0.6 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.6.md): Wait for a later window observation without busy polling.

## 140.0.7 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.7.md): Stop observing a child that exits during a later refresh.

## 140.0.8 - 2026-12-22

- [Change / startup-observation](docs/RELEASE-140.0.8.md): Categorize inaccessible process properties without displaying native errors.

## 140.0.9 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.9.md): Validate the observation interval before any process operation.

## 140.0.10 - 2026-12-22

- [Regression / startup-observation](docs/RELEASE-140.0.10.md): Check a real one-second wait against the monotonic deadline.

## 141.0.1 - 2026-12-22

- [Change / shareable-status](docs/RELEASE-141.0.1.md): Create a minimal status report for support requests. Provide a minimal status document with independent app and proxy error codes.

## 141.0.2 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.2.md): Hide a missing configuration filename while retaining its context.

## 141.0.3 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.3.md): Do not include explicit remote hostnames or bypass tokens in rejected status.

## 141.0.4 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.4.md): Exclude private check targets even if provided in a valid profile.

## 141.0.5 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.5.md): Keep sharing compatible with an offline check while disallowing compact text.

## 141.0.6 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.6.md): Project discovery counts rather than copying per-attempt evidence.

## 141.0.7 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.7.md): Handle a failed discovery report without copying its exception text.

## 141.0.8 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.8.md): Preserve health and transport scope from a successful loopback check.

## 141.0.9 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.9.md): Keep a rejected HTTP status and authentication category in a support report.

## 141.0.10 - 2026-12-22

- [Regression / shareable-status](docs/RELEASE-141.0.10.md): Keep the wildcard disclosure boolean without the configured domain list.

## 142.0.1 - 2026-12-22

- [Change / package-map](docs/RELEASE-142.0.1.md): Share explicit portable file mappings between packaging and verification. Define the exact portable entry list independently from the current checkout.

## 142.0.2 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.2.md): Resolve the quick-start guide as the portable readme.

## 142.0.3 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.3.md): Verify all mapped runtime sources exist and fit the package size policy.

## 142.0.4 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.4.md): Do not expose user settings even when a local profile exists beside the package inputs.

## 142.0.5 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.5.md): Reject case-only entry aliases and noncanonical ZIP separators.

## 142.0.6 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.6.md): Reject missing runtime inputs by their logical portable name.

## 142.0.7 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.7.md): Reject an empty package input before it can become a zero-byte ZIP entry.

## 142.0.8 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.8.md): Distinguish a directory named like a runtime file from a real file.

## 142.0.9 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.9.md): Enforce the per-entry byte ceiling exactly.

## 142.0.10 - 2026-12-22

- [Regression / package-map](docs/RELEASE-142.0.10.md): Keep one caller from leaking local map edits into a later package.

## 143.0.1 - 2026-12-22

- [Change / zip-inventory](docs/RELEASE-143.0.1.md): Validate the portable ZIP directory without extraction. Index the exact runtime entries independently of central directory order.

## 143.0.2 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.2.md): Reject an archive missing just one dependency or all entries.

## 143.0.3 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.3.md): Reject repeated names even when individual metadata agrees.

## 143.0.4 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.4.md): Reject unexpected private settings and source-only scripts.

## 143.0.5 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.5.md): Require the original case and canonical entry separator.

## 143.0.6 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.6.md): Exclude directory entries as well as non-relative ZIP paths.

## 143.0.7 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.7.md): Reject non-regular Unix file types and Windows directory or reparse attributes.

## 143.0.8 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.8.md): Check individual uncompressed byte limits before opening any member.

## 143.0.9 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.9.md): Bound the sum even when each declared entry fits its own limit.

## 143.0.10 - 2026-12-22

- [Regression / zip-inventory](docs/RELEASE-143.0.10.md): Read the real package directory without extracting or executing any member.

## 144.0.1 - 2026-12-22

- [Change / zip-content](docs/RELEASE-144.0.1.md): Check bounded decompression against the source payload. Preserve a one-byte array and leave its stream open for the caller.

## 144.0.2 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.2.md): Honor the current stream position for binary member data.

## 144.0.3 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.3.md): Refuse unsupported lengths without consuming a single byte.

## 144.0.4 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.4.md): Treat a short final read as data loss rather than zero padding.

## 144.0.5 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.5.md): Stop reading immediately after the first surplus byte.

## 144.0.6 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.6.md): Check the member digest against a fixed independent byte vector.

## 144.0.7 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.7.md): Read one full-size member without PowerShell byte enumeration.

## 144.0.8 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.8.md): Match all portable names and compare the mapped readme digest with the guide.

## 144.0.9 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.9.md): Detect a version mismatch before opening a stream of the wrong length.

## 144.0.10 - 2026-12-22

- [Regression / zip-content](docs/RELEASE-144.0.10.md): Detect a same-length substitution rather than trusting a length check.

## 145.0.1 - 2026-12-22

- [Change / verify-package](docs/RELEASE-145.0.1.md): Verify a Windows ZIP against a trusted source copy. Verify a complete package without requiring a caller-provided digest.

## 145.0.2 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.2.md): Accept an uppercase digest and produce one JSON document with per-member hashes.

## 145.0.3 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.3.md): Reject a mismatched pin before trying to interpret the container.

## 145.0.4 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.4.md): Do not treat blank or malformed explicit digest values as an unpinned check.

## 145.0.5 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.5.md): Reject absent files without disclosing parent paths or private names.

## 145.0.6 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.6.md): Require a ZIP file rather than a directory or a renamed file.

## 145.0.7 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.7.md): Reject zero-length and oversized package files prior to decoding.

## 145.0.8 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.8.md): Release the input handle after rejecting a corrupt directory.

## 145.0.9 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.9.md): Reject a genuine ZIP containing an unexpected file even with a matching container pin.

## 145.0.10 - 2026-12-22

- [Regression / verify-package](docs/RELEASE-145.0.10.md): Reject a modified VERSION inside a real package and leave the original untouched.

## 146.0.1 - 2026-12-22

- [Change / publish-zip](docs/RELEASE-146.0.1.md): Stage and verify a portable build before revealing its final name. Publish a package with a positive verification flag and accurate file metadata.

## 146.0.2 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.2.md): Return exactly the same digest as an independent post-publication read.

## 146.0.3 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.3.md): Leave no hidden staging files after a normal build.

## 146.0.4 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.4.md): Keep a caller-supplied bracketed path literal in a JSON build.

## 146.0.5 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.5.md): Preserve a pre-existing unrelated file at the target even if it is empty.

## 146.0.6 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.6.md): Reject a wrong extension before creating parent directories.

## 146.0.7 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.7.md): Abort without a partial archive if the last source entry is absent.

## 146.0.8 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.8.md): Apply the aggregate byte budget to source files even when compression would hide the overage.

## 146.0.9 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.9.md): Remove the temporary file when a verifier raises a terminating error.

## 146.0.10 - 2026-12-22

- [Regression / publish-zip](docs/RELEASE-146.0.10.md): Do not publish when the staged verifier reports a different version.

## 147.0.1 - 2026-12-22

- [Change / manifest-root](docs/RELEASE-147.0.1.md): Validate the manifest root and share the bounded version reader. Resolve literal brackets and trim a normal CRLF version terminator.

## 147.0.2 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.2.md): Reject a nonexistent root rather than falling back to the current directory.

## 147.0.3 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.3.md): Reject a file masquerading as the source root.

## 147.0.4 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.4.md): Fail before writing reports when VERSION cannot be found.

## 147.0.5 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.5.md): Do not mistake a directory for version text.

## 147.0.6 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.6.md): Prevent invalid release text from leaking via errors in either entry point.

## 147.0.7 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.7.md): Reject decimal glyphs outside the ASCII release tag alphabet.

## 147.0.8 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.8.md): Reject incomplete versions, extra fields and embedded line breaks.

## 147.0.9 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.9.md): Keep version input bounded even when most of it is whitespace.

## 147.0.10 - 2026-12-22

- [Regression / manifest-root](docs/RELEASE-147.0.10.md): Use the same decoded version and the exact encoded byte length.

## 148.0.1 - 2026-12-22

- [Change / manifest-inventory](docs/RELEASE-148.0.1.md): Cover hidden source files and bind hashes to the measured stream. Include a legitimate hidden runtime source in the manifest.

## 148.0.2 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.2.md): Descend through hidden workflow folders without entering Git object storage.

## 148.0.3 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.3.md): Exclude environment files at any depth without excluding similar source names.

## 148.0.4 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.4.md): Skip private named settings and shortcut files without hiding the example configuration.

## 148.0.5 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.5.md): Distinguish reserved output directories from ordinary filenames and near matches.

## 148.0.6 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.6.md): Filter numbered backup files and legacy test launchers without treating infixes as extensions.

## 148.0.7 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.7.md): Include zero-byte source files with the correct empty digest.

## 148.0.8 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.8.md): Read literal binary content without newline or text conversion.

## 148.0.9 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.9.md): Fail on a locked source without writing a partial manifest or exposing its filename.

## 148.0.10 - 2026-12-22

- [Regression / manifest-inventory](docs/RELEASE-148.0.10.md): Remove checkout location and modification time from the content digest.

## 149.0.1 - 2026-12-22

- [Change / manifest-publish](docs/RELEASE-149.0.1.md): Prevent a manifest output from overwriting unrelated data. Write a new file through a staged rename without leaving any temporary files.

## 149.0.2 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.2.md): Prevent accidental use of VERSION or PowerShell source as a report location.

## 149.0.3 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.3.md): Keep both application config paths reserved even before those files exist.

## 149.0.4 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.4.md): Do not create paths inside Git bookkeeping directories.

## 149.0.5 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.5.md): Reject unrelated JSON at the destination and preserve its original bytes.

## 149.0.6 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.6.md): Do not accept a different document just because its byte count matches.

## 149.0.7 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.7.md): Do not rewrite even the timestamp of an identical deterministic report.

## 149.0.8 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.8.md): Exclude an in-tree literal destination on both first generation and replay.

## 149.0.9 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.9.md): Keep an existing directory ending in json unchanged.

## 149.0.10 - 2026-12-22

- [Regression / manifest-publish](docs/RELEASE-149.0.10.md): Require a fresh filename when contents change between builds.

## 150.0.1 - 2026-12-22

- [Change / manifest-delta](docs/RELEASE-150.0.1.md): Compare inventories without opening any filenames from a reference. Recognize an unchanged file list and keep empty detail fields as arrays.

## 150.0.2 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.2.md): Do not disclose paths in the default change summary.

## 150.0.3 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.3.md): Detect missing files when the new inventory is empty.

## 150.0.4 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.4.md): Treat a case-only rename as removal followed by addition.

## 150.0.5 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.5.md): Report both a size change and a same-size digest change just once.

## 150.0.6 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.6.md): Require strictly increasing paths rather than silently taking the last duplicate.

## 150.0.7 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.7.md): Reject path traversal, host paths and separators that break digest framing.

## 150.0.8 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.8.md): Forbid type coercion in byte metadata but accept large integer sizes.

## 150.0.9 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.9.md): Require canonical uppercase per-file hexadecimal metadata.

## 150.0.10 - 2026-12-22

- [Regression / manifest-delta](docs/RELEASE-150.0.10.md): Match an independently calculated schema-2 inventory digest with no CRLF.

## 151.0.1 - 2026-12-22

- [Change / verify-source](docs/RELEASE-151.0.1.md): Verify a complete exported source directory against a release manifest. Verify the full reference without exposing names in machine output.

## 151.0.2 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.2.md): Accept a relocated export and a reference that recorded a generation timestamp.

## 151.0.3 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.3.md): Expose a same-length edit only in explicitly requested detail output.

## 151.0.4 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.4.md): Return both sides of a renamed file without opening reference paths.

## 151.0.5 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.5.md): Ignore local settings and the reserved in-tree release report.

## 151.0.6 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.6.md): Detect a version metadata mismatch even with a matching inventory digest.

## 151.0.7 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.7.md): Reject a declared count that disagrees with the inventory.

## 151.0.8 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.8.md): Do not trust a changed file row paired with a stale content digest.

## 151.0.9 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.9.md): Reject malformed and unsupported reports with a bounded generic error.

## 151.0.10 - 2026-12-22

- [Regression / verify-source](docs/RELEASE-151.0.10.md): Require a VERSION inventory row even for a recomputed reference digest.

## 152.0.1 - 2026-12-22

- [Fix / profile-metadata](docs/RELEASE-152.0.1.md): Fix metadata for hidden and vanishing configuration files. Read hidden configuration metadata by literal path and preserve byte size.

## 152.0.2 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.2.md): Keep the distinction between absent optional settings and a loaded empty profile.

## 152.0.3 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.3.md): Classify an existing directory as a configuration error rather than an absent file.

## 152.0.4 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.4.md): Prove observed files are still required when the reader runs.

## 152.0.5 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.5.md): List only supplied fields in canonical rather than JSON property order.

## 152.0.6 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.6.md): Expose timeout values without conflating the seconds and milliseconds defaults.

## 152.0.7 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.7.md): Do not echo the configured application path or raw arguments.

## 152.0.8 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.8.md): Count only distinct normalized bypass entries without revealing their names.

## 152.0.9 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.9.md): Withhold supplied fields and timeout values on an invalid schema.

## 152.0.10 - 2026-12-22

- [Regression / profile-metadata](docs/RELEASE-152.0.10.md): Do not leak a previous call into an empty-path result.

## 153.0.1 - 2026-12-22

- [Change / profile-diff](docs/RELEASE-153.0.1.md): Compare resolved configuration settings without returning their values. Report explicit defaults without claiming the settings changed.

## 153.0.2 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.2.md): Compare by canonical names independently of JSON casing and property order.

## 153.0.3 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.3.md): Normalize equivalent IPv6 endpoint spellings and DNS target case.

## 153.0.4 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.4.md): Separate actual transport changes from field presence.

## 153.0.5 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.5.md): Keep argument boundaries when a separator occurs inside a token.

## 153.0.6 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.6.md): Distinguish missing arguments, empty arrays and an array containing an empty string.

## 153.0.7 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.7.md): Preserve spelling in raw arguments and avoid disclosing arbitrary user text.

## 153.0.8 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.8.md): Compare normalized bypass lists rather than input punctuation.

## 153.0.9 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.9.md): Report a malformed base before attempting to compare two invalid files.

## 153.0.10 - 2026-12-22

- [Regression / profile-diff](docs/RELEASE-153.0.10.md): Refuse a comparison that requires unapproved remote proxy use.

## 154.0.1 - 2026-12-22

- [Change / compare-cli](docs/RELEASE-154.0.1.md): Add offline profile comparison to the status command. Expose the two-profile comparison separately from status and health.

## 154.0.2 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.2.md): Compare a profile to built-in defaults with no implicit local settings.

## 154.0.3 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.3.md): Keep the compact summary free of input paths and show changed field names.

## 154.0.4 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.4.md): Refuse an accidental runtime request instead of starting discovery.

## 154.0.5 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.5.md): Prevent a network override from being silently ignored during a file comparison.

## 154.0.6 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.6.md): Keep an explicit missing comparison distinct from a missing optional base.

## 154.0.7 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.7.md): Keep an explicit missing baseline distinct from built-in defaults.

## 154.0.8 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.8.md): Do not turn an explicitly empty comparison path into a one-file check.

## 154.0.9 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.9.md): Confirm shareable comparison reveals no private settings or paths.

## 154.0.10 - 2026-12-22

- [Regression / compare-cli](docs/RELEASE-154.0.10.md): Compare identical files even when process, listener and registry commands are unavailable.

## 155.0.1 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.1.md): Pair offline warning codes with concrete remediation hints. Explain how to remove competing server assignments.

## 155.0.2 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.2.md): Recommend consolidating repeated Chromium bypass options.

## 155.0.3 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.3.md): Explain why a direct switch can disagree with proxy health.

## 155.0.4 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.4.md): Explain the PAC conflict without returning the PAC URL.

## 155.0.5 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.5.md): Clarify the conflict between automatic detection and explicit options.

## 155.0.6 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.6.md): Recommend the more restrictive local validation mode.

## 155.0.7 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.7.md): Explain how to reactivate a bypass list in the file.

## 155.0.8 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.8.md): Explain the precedence of an explicit bypass argument.

## 155.0.9 - 2026-12-22

- [Change / warning-advice](docs/RELEASE-155.0.9.md): Identify the child environment setting behind a wildcard bypass.

## 155.0.10 - 2026-12-22

- [Regression / warning-advice](docs/RELEASE-155.0.10.md): Return aligned hints for combined warnings and an empty list on invalid input.

## 156.0.1 - 2026-12-22

- [Change / config-exit](docs/RELEASE-156.0.1.md): Allow automation to fail on invalid settings, warnings or setting drift. Give a clean profile an explicit successful exit even after another script failed.

## 156.0.2 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.2.md): Return invalid-input exit status without losing the JSON error context.

## 156.0.3 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.3.md): Allow advisory results when only invalid input should fail a build.

## 156.0.4 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.4.md): Elevate valid warnings to exit three only on explicit request.

## 156.0.5 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.5.md): Give input errors priority over warning and drift exits.

## 156.0.6 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.6.md): Use exit four only for a valid comparison with changed settings.

## 156.0.7 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.7.md): Ignore explicit default presence for the comparison gate.

## 156.0.8 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.8.md): Do not use a configuration-only gate for runtime probes.

## 156.0.9 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.9.md): Refuse a warning policy on reports that compare fields instead of warnings.

## 156.0.10 - 2026-12-22

- [Regression / config-exit](docs/RELEASE-156.0.10.md): Propagate invalid-profile status to a separate PowerShell process with parseable stdout.

## 157.0.1 - 2026-12-22

- [Fix / render-command](docs/RELEASE-157.0.1.md): Fix meaningful whitespace loss and share the process argument renderer. Preserve Unicode whitespace that is not a Windows argument separator.

## 157.0.2 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.2.md): Preserve trailing spaces inside the final unterminated quoted token.

## 157.0.3 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.3.md): Retain the original raw tail after adding both proxy options.

## 157.0.4 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.4.md): Keep switch insertion before an explicit end-of-options marker.

## 157.0.5 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.5.md): Distinguish a partial preview from a fully determined command length.

## 157.0.6 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.6.md): An explicit Chromium server switch can make the tail independent of discovery.

## 157.0.7 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.7.md): Stop oversized list payloads before attempting Windows quoting.

## 157.0.8 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.8.md): Reject excessive argument counts without allocating a rendered command.

## 157.0.9 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.9.md): Keep literal bracket characters in the process working directory.

## 157.0.10 - 2026-12-22

- [Regression / render-command](docs/RELEASE-157.0.10.md): Use the same rendered bytes and quoting in launch preparation and preview.

## 158.0.1 - 2026-12-22

- [Change / offline-plan](docs/RELEASE-158.0.1.md): Preview the launch command without looking up an app or opening a connection. Return a distinct plan without invoking process, registry or network commands.

## 158.0.2 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.2.md): Calculate configured command size even if the application and port do not exist.

## 158.0.3 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.3.md): Keep auto discovery limits visible without guessing the eventual proxy length.

## 158.0.4 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.4.md): Preview inherited list arguments and application settings without exposing values.

## 158.0.5 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.5.md): Preserve deliberately empty command-line lists over nonempty profile arguments.

## 158.0.6 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.6.md): Calculate a full length when Chromium injection is disabled for auto selection.

## 158.0.7 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.7.md): Reject an invalid executable shape without revealing its path.

## 158.0.8 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.8.md): Validate remote policy without opening any proxy connection.

## 158.0.9 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.9.md): Reject incompatible owner and protocol-only policies during preview.

## 158.0.10 - 2026-12-22

- [Regression / offline-plan](docs/RELEASE-158.0.10.md): Reject conflicting preview and validation modes before any runtime checks.

## 159.0.1 - 2026-12-22

- [Change / no-proxy-budget](docs/RELEASE-159.0.1.md): Detect oversized merged NO_PROXY values without truncating bypass rules. Measure a single environment value independently of the overall environment block.

## 159.0.2 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.2.md): Treat no tokens as zero units without a negative separator adjustment.

## 159.0.3 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.3.md): Include exactly one separator between successive entries at the policy boundary.

## 159.0.4 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.4.md): Count non-BMP characters as UTF-16 pairs in inherited names.

## 159.0.5 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.5.md): Report the length of the actual normalized process value including inherited settings.

## 159.0.6 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.6.md): Avoid charging the merged budget twice for the same host rule.

## 159.0.7 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.7.md): Return counts rather than oversized private contents on the diagnostic path.

## 159.0.8 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.8.md): Require a complete value or fail with a stable environment error code.

## 159.0.9 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.9.md): Stop process preparation without editing the parent when the merged rules are over budget.

## 159.0.10 - 2026-12-22

- [Regression / no-proxy-budget](docs/RELEASE-159.0.10.md): Apply the cap after deduplication rather than to the sum of registry fragments.

## 160.0.1 - 2026-12-22

- [Change / bypass-sources](docs/RELEASE-160.0.1.md): Select which existing NO_PROXY rules to inherit. Preserve existing behavior when the source is not specified.

## 160.0.2 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.2.md): Read only the parent process when Windows settings are disabled.

## 160.0.3 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.3.md): Ignore an inherited wildcard when only Windows rules are selected.

## 160.0.4 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.4.md): Read neither source when an isolated child environment is requested.

## 160.0.5 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.5.md): Retain user additions in isolation and canonicalize duplicate loopback entries.

## 160.0.6 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.6.md): Do not confuse an explicit wildcard with one inherited from the environment.

## 160.0.7 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.7.md): Avoid emitting source labels or default policy names as bypass tokens.

## 160.0.8 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.8.md): Allow a narrow scope to skip an oversized unused source completely.

## 160.0.9 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.9.md): Keep invalid explicit rules invalid even with all inheritance disabled.

## 160.0.10 - 2026-12-22

- [Regression / bypass-sources](docs/RELEASE-160.0.10.md): Do not cache or transfer a previous selection to subsequent calls.

## 161.0.1 - 2026-12-22

- [Change / inheritance-cli](docs/RELEASE-161.0.1.md): Control bypass inheritance in both runtime commands. Keep both NO_PROXY name variants isolated in a new process environment.

## 161.0.2 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.2.md): Honor the process-only choice in actual start info.

## 161.0.3 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.3.md): Honor Windows-only inheritance without canceling explicit additions.

## 161.0.4 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.4.md): Keep explicit Chromium settings independent of environment inheritance.

## 161.0.5 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.5.md): Expose the inheritance choice in a no-network launch preview.

## 161.0.6 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.6.md): Report the resulting rule counts during runtime status inspection.

## 161.0.7 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.7.md): Share only the inheritance policy and fit indicator without revealing bypass values.

## 161.0.8 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.8.md): Keep runtime inheritance overrides out of file-only inspection.

## 161.0.9 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.9.md): Carry the source choice through a genuine loopback validation result.

## 161.0.10 - 2026-12-22

- [Regression / inheritance-cli](docs/RELEASE-161.0.10.md): Verify the isolated environment in an actual short-lived child, not only the start info.

## 162.0.1 - 2026-12-22

- [Change / profile-inheritance](docs/RELEASE-162.0.1.md): Persist NO_PROXY source selection in a profile. Preserve the default for old profiles and built-in settings.

## 162.0.2 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.2.md): Normalize allowed source spelling to a predictable enumeration.

## 162.0.3 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.3.md): Reject empty, unknown and padded choices without echoing the supplied value.

## 162.0.4 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.4.md): Require a real JSON string rather than booleans, integers or null.

## 162.0.5 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.5.md): Use profile inheritance in the offline preview without registry access.

## 162.0.6 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.6.md): Apply a canonical command-line override without changing the file.

## 162.0.7 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.7.md): Apply an isolated profile to the runtime status summary.

## 162.0.8 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.8.md): Prefer an explicitly supplied default over the file on status as well as startup.

## 162.0.9 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.9.md): Do not hide an invalid profile by overriding the same field on the command line.

## 162.0.10 - 2026-12-22

- [Regression / profile-inheritance](docs/RELEASE-162.0.10.md): Distinguish explicit inheritance changes in an offline comparison.

## 163.0.1 - 2026-12-22

- [Change / profile-discovery](docs/RELEASE-163.0.1.md): Persist discovery scope, scheduling budget and candidate cap. Use identical default discovery policy for old and absent profiles.

## 163.0.2 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.2.md): Accept exactly the discovery sources offered by the command line.

## 163.0.3 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.3.md): Reject invalid candidate limits before considering a runtime proxy.

## 163.0.4 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.4.md): Require an integer in the enabled budget range or an explicit zero.

## 163.0.5 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.5.md): Honor the smallest and largest allowed configuration values.

## 163.0.6 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.6.md): Show the file discovery settings in a launch plan without opening a listener.

## 163.0.7 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.7.md): Allow command-line zero and default values to override profile limits.

## 163.0.8 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.8.md): Keep launch and status overrides independent between successive invocations.

## 163.0.9 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.9.md): Reject a malformed policy before contacting even an explicit loopback proxy.

## 163.0.10 - 2026-12-22

- [Regression / profile-discovery](docs/RELEASE-163.0.10.md): Compare discovery policy in canonical order even when input properties are reversed.

## 164.0.1 - 2026-12-22

- [Change / profile-owner](docs/RELEASE-164.0.1.md): Apply the same owner-path requirement in profiles and runtime checks. Keep path evidence optional by default for compatibility.

## 164.0.2 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.2.md): Require a JSON boolean for the ownership policy.

## 164.0.3 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.3.md): Recognize an unused remote permission without weakening automatic owner checks.

## 164.0.4 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.4.md): Identify explicit mode conflicts with a stable code, hint and context.

## 164.0.5 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.5.md): Preserve file owner requirements in the offline plan unless explicitly overridden.

## 164.0.6 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.6.md): Allow removal of a conflicting remote permission before enforcing effective settings.

## 164.0.7 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.7.md): Make an inconsistent comparison profile invalid rather than merely different.

## 164.0.8 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.8.md): Do not issue a loopback request when ownership and validation mode conflict.

## 164.0.9 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.9.md): Keep the local owner requirement when a proxy is explicitly selected on the CLI.

## 164.0.10 - 2026-12-22

- [Regression / profile-owner](docs/RELEASE-164.0.10.md): Classify an ownership policy change separately from a proxy URL change.

## 165.0.1 - 2026-12-22

- [Fix / status-origin](docs/RELEASE-165.0.1.md): Fix profile origin reporting when files change during validation. Take the resolved source path from the same snapshot as loaded settings.

## 165.0.2 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.2.md): Keep hidden profiles loaded even without a successful Resolve-Path call.

## 165.0.3 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.3.md): Do not erase evidence of an earlier load if a profile is renamed during status collection.

## 165.0.4 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.4.md): Distinguish explicitly disabled configuration from a missing file.

## 165.0.5 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.5.md): Preserve a failed read as unavailable rather than reporting the fallback as the source.

## 165.0.6 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.6.md): Return only explicitly set profile fields in canonical order.

## 165.0.7 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.7.md): Count explicitly bound false and zero as real overrides.

## 165.0.8 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.8.md): Do not report an override for an option absent from the file.

## 165.0.9 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.9.md): Leave origin paths and profile field inventories out of support output.

## 165.0.10 - 2026-12-22

- [Regression / status-origin](docs/RELEASE-165.0.10.md): Report a missing required file separately and never synthesize a loaded profile.

## 166.0.1 - 2026-12-22

- [Change / plan-warnings](docs/RELEASE-166.0.1.md): Explain the effective launch settings after command-line overrides. Keep file-only and resolved warnings aligned when no override is supplied.

## 166.0.2 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.2.md): Remove an obsolete PAC warning when the user clears raw profile arguments.

## 166.0.3 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.3.md): Warn on a command-line PAC option even when the profile did not contain it.

## 166.0.4 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.4.md): Suppress a profile wildcard warning when the CLI provides a narrow replacement.

## 166.0.5 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.5.md): Warn when the CLI disables the file Chromium list.

## 166.0.6 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.6.md): Detect a file rule displaced by an explicit argument before the terminator.

## 166.0.7 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.7.md): Do not flag a disabled file list when it was replaced on the command line.

## 166.0.8 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.8.md): Re-evaluate remote permission when an explicit endpoint replaces auto selection.

## 166.0.9 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.9.md): Keep empty hints in JSON when configuration loading is disabled.

## 166.0.10 - 2026-12-22

- [Regression / plan-warnings](docs/RELEASE-166.0.10.md): Report combined effective warnings in deterministic order after tokenization.

## 167.0.1 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.1.md): Provide an editor schema and a complete copyable profile. Describe exactly the known configuration keys in runtime order.

## 167.0.2 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.2.md): Keep the distributed example equivalent to all built-in defaults.

## 167.0.3 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.3.md): Match each documented default with the corresponding runtime type and value.

## 167.0.4 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.4.md): Record the mutually exclusive argument representations without requiring both.

## 167.0.5 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.5.md): Match timeout and discovery boundary documentation with the loader.

## 167.0.6 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.6.md): Keep the two source enumerations separate and executable.

## 167.0.7 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.7.md): Keep the routing and startup switches boolean rather than accepting quoted truthy values.

## 167.0.8 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.8.md): Exercise a list-based profile through the actual loader and available schema validator.

## 167.0.9 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.9.md): Reject unknown fields, mixed arguments and invalid ranges in both available validators.

## 167.0.10 - 2026-12-22

- [Regression / profile-schema](docs/RELEASE-167.0.10.md): Use case-sensitive canonical editor spelling without removing runtime compatibility.

## 168.0.1 - 2026-12-22

- [Change / profile-shortcut](docs/RELEASE-168.0.1.md): Encode an explicit profile in a canonical shortcut command. Let a profile choose its own proxy instead of silently forcing automatic discovery.

## 168.0.2 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.2.md): Recognize a canonical profile without touching its file or exposing the path.

## 168.0.3 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.3.md): Round-trip simultaneous executable and profile pins including spaces and brackets.

## 168.0.4 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.4.md): Keep the existing auto shortcut argument bytes and ownership flags.

## 168.0.5 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.5.md): Reject relative paths, alternate streams and paths containing traversal components.

## 168.0.6 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.6.md): Require a local literal JSON filename without environment expansion or quotes.

## 168.0.7 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.7.md): Refuse unrecognized extra switches appended to a profile shortcut.

## 168.0.8 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.8.md): Do not authorize an alternate executable or a launcher from a different checkout.

## 168.0.9 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.9.md): Reject a profile path replaced with an option-like relative value.

## 168.0.10 - 2026-12-22

- [Regression / profile-shortcut](docs/RELEASE-168.0.10.md): Require the canonical command even when redundant quoting gives identical tokens.

## 169.0.1 - 2026-12-22

- [Change / install-profile](docs/RELEASE-169.0.1.md): Create independent Windows shortcuts for selected profiles. Create a verified profile-aware shortcut without embedding its endpoint or pinning its app.

## 169.0.2 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.2.md): Preview the file-backed shortcut without writing it or checking application existence.

## 169.0.3 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.3.md): Expose profile pin presence in metadata without revealing the command.

## 169.0.4 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.4.md): Pin both file and application only when the application override is explicit.

## 169.0.5 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.5.md): Reject an explicit absent profile even for a dry run.

## 169.0.6 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.6.md): Reject an invalid profile even if an explicit app path would otherwise be usable.

## 169.0.7 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.7.md): Preserve the original auto mode and its command-line proxy selection.

## 169.0.8 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.8.md): Archive a profile shortcut even after the profile file has disappeared.

## 169.0.9 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.9.md): Keep the prior auto link as a byte-identical backup during migration.

## 169.0.10 - 2026-12-22

- [Regression / install-profile](docs/RELEASE-169.0.10.md): Keep a profile path stable across changes to the current shell directory.

## 170.0.1 - 2026-12-22

- [Change / backup-details](docs/RELEASE-170.0.1.md): Inspect individual shortcut backup slots and their digests. Expose slot zero and hash the original bytes without relying on shortcut ownership.

## 170.0.2 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.2.md): Look up a numbered backup by suffix rather than its position in a sparse list.

## 170.0.3 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.3.md): Keep directory lookalikes out of the restore inventory.

## 170.0.4 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.4.md): Report an empty backup without presenting a usable digest.

## 170.0.5 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.5.md): Avoid reading arbitrary large files that happen to have a backup name.

## 170.0.6 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.6.md): Keep an exclusive lock from failing the whole metadata report.

## 170.0.7 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.7.md): Only calculate optional backup digests when explicitly requested.

## 170.0.8 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.8.md): Retain stable numeric order across gaps, including the unnumbered original.

## 170.0.9 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.9.md): Ignore noncanonical numbered backups and preserve wildcard-like names literally.

## 170.0.10 - 2026-12-22

- [Regression / backup-details](docs/RELEASE-170.0.10.md): Provide a fresh content hash after an equal-length file replacement.

## 171.0.1 - 2026-12-22

- [Change / restore-shortcut](docs/RELEASE-171.0.1.md): Restore a recognized shortcut command from an archived slot. Recreate a recognized shortcut command without consuming its source backup.

## 171.0.2 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.2.md): Preview a restore without creating a link or asserting ownership.

## 171.0.3 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.3.md): Never restore over a current shortcut even if the archive is still recognized.

## 171.0.4 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.4.md): Reject missing, empty and irregular backup slots before staging anything.

## 171.0.5 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.5.md): Prevent replacement switches and path overrides during recovery.

## 171.0.6 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.6.md): Reject wrong or malformed backup pins before creating any temporary link.

## 171.0.7 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.7.md): Refuse an unrelated Windows link even when its backup digest is correct.

## 171.0.8 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.8.md): Preserve the exact profile and executable selections of an archived command.

## 171.0.9 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.9.md): Select the requested backup suffix rather than guessing which slot is latest.

## 171.0.10 - 2026-12-22

- [Regression / restore-shortcut](docs/RELEASE-171.0.10.md): Do not carry custom link descriptions from the backup into a fresh launcher link.

## 172.0.1 - 2026-12-22

- [Change / diagnostic-profile](docs/RELEASE-172.0.1.md): Use the same explicit proxy profile in connectivity diagnostics. Use a proxy-only default for an explicit file even when proxy selection fails.

## 172.0.2 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.2.md): Use configured probe settings without inheriting application argument contents.

## 172.0.3 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.3.md): Keep explicit diagnostic overrides ahead of profile values.

## 172.0.4 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.4.md): Use the endpoint authority instead of a file target when explicitly requested.

## 172.0.5 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.5.md): Never contact even a direct route when a selected profile is malformed.

## 172.0.6 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.6.md): Require explicitly selected files rather than falling back to automatic discovery.

## 172.0.7 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.7.md): Reject a direct-only profile combination rather than ignoring the file.

## 172.0.8 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.8.md): Enforce owner policy before any diagnostic request is made.

## 172.0.9 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.9.md): Do not disclose the hostname of an unapproved profile proxy.

## 172.0.10 - 2026-12-22

- [Regression / diagnostic-profile](docs/RELEASE-172.0.10.md): Read the explicit proxy from a real profile and send the preflight to the loopback fixture.

## 173.0.1 - 2026-12-22

- [Fix / remote-privacy](docs/RELEASE-173.0.1.md): Fix repository health reports that could print credentials from Git URLs. Keep simple GitHub HTTPS names recognizable to maintainers.

## 173.0.2 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.2.md): Preserve both common non-secret Git SSH spellings.

## 173.0.3 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.3.md): Do not render usernames, passwords or token-only URL authorities.

## 173.0.4 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.4.md): Suppress both query and fragment values without trying to parse secrets.

## 173.0.5 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.5.md): Do not disclose local paths or custom server addresses.

## 173.0.6 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.6.md): Anchor the GitHub authority rather than accepting suffix and prefix lookalikes.

## 173.0.7 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.7.md): Avoid printing unexpected path segments and percent-encoded text.

## 173.0.8 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.8.md): Reject multiple records and control characters as one unsafe display value.

## 173.0.9 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.9.md): Distinguish absent remotes from configured but hidden locations.

## 173.0.10 - 2026-12-22

- [Regression / remote-privacy](docs/RELEASE-173.0.10.md): Prove the command sanitizes both actual remotes in a temporary Git repository.

## 174.0.1 - 2026-12-22

- [Change / checkout-health](docs/RELEASE-174.0.1.md): Make checkout health distinguish local refs, root validity and origin state. Reject a plain source folder rather than returning an empty clean repository.

## 174.0.2 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.2.md): Reject a nested folder with a VERSION file and a Git ancestor.

## 174.0.3 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.3.md): Return an explicit error for an unborn branch with no history.

## 174.0.4 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.4.md): Treat a missing origin tracking reference as unknown rather than a mismatch.

## 174.0.5 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.5.md): Require real tracking refs instead of branches named after remotes.

## 174.0.6 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.6.md): Recognize a locally synchronized fork and upstream without network traffic.

## 174.0.7 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.7.md): Detect a local commit ahead of the cached fork and upstream refs.

## 174.0.8 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.8.md): Count untracked files individually while keeping their names out of JSON.

## 174.0.9 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.9.md): Exclude aliases and four-part tags from numeric latest-version selection.

## 174.0.10 - 2026-12-22

- [Regression / checkout-health](docs/RELEASE-174.0.10.md): Keep a detached release tag visible without claiming a current branch.

## 175.0.1 - 2026-12-22

- [Change / offline-contract](docs/RELEASE-175.0.1.md): Check offline JSON shapes and values across PowerShell engines. Validate all three real offline documents against their distinct expected types.

## 175.0.2 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.2.md): Reject missing or coerced schema metadata even when other fields agree.

## 175.0.3 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.3.md): Reject a wrong program version or mismatched result kind.

## 175.0.4 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.4.md): Detect a flattened empty list in configuration output.

## 175.0.5 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.5.md): Refuse a string where a JSON boolean was expected.

## 175.0.6 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.6.md): Require concrete evidence that the right example file was compared.

## 175.0.7 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.7.md): Reject contradictory comparison results with a nonempty change list.

## 175.0.8 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.8.md): Catch a single warning serialized as a scalar instead of a JSON array.

## 175.0.9 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.9.md): Reject a plan warning whose detail belongs to another warning.

## 175.0.10 - 2026-12-22

- [Regression / offline-contract](docs/RELEASE-175.0.10.md): Do not certify previews that report runtime checks or an invented exact size.

## 176.0.1 - 2026-12-22

- [Change / scenario-index](docs/RELEASE-176.0.1.md): Audit release notes against executable scenarios without running test code. Read two top-level declarations without executing the fixture script.

## 176.0.2 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.2.md): Require a supported three-part version for the scenario layout.

## 176.0.3 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.3.md): Refuse two files claiming the same numeric group.

## 176.0.4 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.4.md): Check that the series catalog actually links the script.

## 176.0.5 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.5.md): Ignore text in comments and strings instead of counting it as executable code.

## 176.0.6 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.6.md): Reject duplicate names even when their assertion bodies differ.

## 176.0.7 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.7.md): Reject a duplicated changelog heading without relying on substring counts.

## 176.0.8 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.8.md): Check the exact replay command and its case number.

## 176.0.9 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.9.md): Catch drift between a release note and the scenario name it documents.

## 176.0.10 - 2026-12-22

- [Regression / scenario-index](docs/RELEASE-176.0.10.md): Audit the real source tree through the current version rather than a fixed count.

## 177.0.1 - 2026-12-22

- [Change / scenario-evidence](docs/RELEASE-177.0.1.md): Require version-matched test counts from each release-gate host. Read the single evidence record from mixed test output without matching surrounding text.

## 177.0.2 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.2.md): Do not treat a successful human-readable message as a scenario count.

## 177.0.3 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.3.md): Reject repeated evidence even if the records are identical.

## 177.0.4 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.4.md): Reject an evidence line containing malformed JSON without echoing its contents.

## 177.0.5 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.5.md): Reject an earlier version report that happens to have the expected counts.

## 177.0.6 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.6.md): Do not let one PowerShell host impersonate the other in the release evidence.

## 177.0.7 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.7.md): Require the parsed series count as well as the total number of tests.

## 177.0.8 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.8.md): Reject a partial pass count even with many recorded assertions.

## 177.0.9 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.9.md): Require at least one assertion per reported case.

## 177.0.10 - 2026-12-22

- [Regression / scenario-evidence](docs/RELEASE-177.0.10.md): Do not coerce numeric text or accept missing counters as valid evidence.

## 178.0.1 - 2026-12-22

- [Change / plan-errors](docs/RELEASE-178.0.1.md): Catch impossible command sizes during offline checks and give safe next steps. Reject a raw argument tail that cannot possibly fit before attempting an application lookup.

## 178.0.2 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.2.md): Account for spaces and quotes added to list arguments in a profile check.

## 178.0.3 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.3.md): Include the configured executable and auto-injected Chromium flags in offline size checks.

## 178.0.4 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.4.md): Do not conflate an empty argument list with a missing one in the offline renderer.

## 178.0.5 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.5.md): Return the same configured size from both profile and launch previews.

## 178.0.6 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.6.md): Explain a bad executable shape without showing the supplied name.

## 178.0.7 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.7.md): Differentiate argument conflicts from malformed JSON list input.

## 178.0.8 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.8.md): Keep individual timeout hints tied to the correct units.

## 178.0.9 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.9.md): Tell the user which check is offline for incompatible switches.

## 178.0.10 - 2026-12-22

- [Regression / plan-errors](docs/RELEASE-178.0.10.md): Provide recovery instructions for both owner conflicts and malformed proxy addresses.

## 179.0.1 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.1.md): Test documented workflows from a clean portable extraction. Check the bundled example using the offline status entry point.

## 179.0.2 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.2.md): Read and validate the copyable JSON example directly from the guide.

## 179.0.3 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.3.md): Run the portable plan without any local file or installed application.

## 179.0.4 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.4.md): Verify the example and built-in defaults do not drift after packaging.

## 179.0.5 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.5.md): Run the documented structured argument form including a final empty argument.

## 179.0.6 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.6.md): Exercise an isolated bypass policy in a portable support report.

## 179.0.7 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.7.md): Preview the named profile shortcut without writing to the desktop.

## 179.0.8 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.8.md): Use the packaged backup inspector on a folder with no existing link.

## 179.0.9 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.9.md): Stop packaged diagnostics on an invalid selected profile before any network request.

## 179.0.10 - 2026-12-22

- [Regression / portable-recipes](docs/RELEASE-179.0.10.md): Resolve every PowerShell script path in the portable guide against its ZIP contents.

## 180.0.1 - 2026-12-22

- [Change / manifest-pin](docs/RELEASE-180.0.1.md): Verify an optional trusted file digest before decoding a release manifest. Verify the exact manifest digest and the actual source in one invocation.

## 180.0.2 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.2.md): Distinguish an unpinned comparison from a trusted file digest check.

## 180.0.3 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.3.md): Accept the lowercase hexadecimal spelling used in a checksum listing.

## 180.0.4 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.4.md): Reject an empty explicit pin rather than silently making it optional.

## 180.0.5 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.5.md): Reject an inventory hash supplied as the whole-file hash.

## 180.0.6 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.6.md): Stop at the digest mismatch before parsing a modified document.

## 180.0.7 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.7.md): Include the trailing line ending rather than hashing a reserialized object.

## 180.0.8 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.8.md): Treat an added UTF-8 byte order mark as a file change.

## 180.0.9 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.9.md): Keep ordinary bounded text reads strict about a malformed explicit pin.

## 180.0.10 - 2026-12-22

- [Regression / manifest-pin](docs/RELEASE-180.0.10.md): Do not treat a correctly pinned report as proof that the source still matches.

## 181.0.1 - 2026-12-22

- [Change / delivery-integrity](docs/RELEASE-181.0.1.md): Connect release-gate evidence to the files shipped in the portable ZIP. Give source and portable inventories a common content fingerprint.

## 181.0.2 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.2.md): Include the portable guide rather than the repository front page.

## 181.0.3 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.3.md): Normalize the order of ZIP member metadata without reordering the input.

## 181.0.4 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.4.md): Do not count source-only test scripts or historical release notes as runtime files.

## 181.0.5 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.5.md): Include raw byte lengths even when a supplied digest remains constant.

## 181.0.6 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.6.md): Reject duplicate logical names before computing a portable summary.

## 181.0.7 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.7.md): Require exact relative casing for every source mapping.

## 181.0.8 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.8.md): Allow either case for SHA hex but reject truncated or invalid input digests.

## 181.0.9 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.9.md): Tie the reported builder fingerprint to a fresh verification of the written archive.

## 181.0.10 - 2026-12-22

- [Regression / delivery-integrity](docs/RELEASE-181.0.10.md): Verify the final portable ZIP against a fully regenerated and pinned source manifest.

## 181.1.0 - 2026-12-22

- [Fix / standalone verification](docs/RELEASE-181.1.0.md): Resolve the source root after Windows PowerShell 5.1 parameter binding. Test both verification commands as native processes from another directory. This maintenance release retains the completed 100-series index.
