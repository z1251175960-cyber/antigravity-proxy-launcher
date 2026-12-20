# Release plan: v0.7 and v0.8

This plan starts the next downstream maintenance round after `v0.6.11`.
The upstream baseline is still `2e91fe4af33b40e42eb12eec076d91963779f20b`;
the original repository remains read-only and releases continue on the
personal fork.

The round contains 20 numbered incremental releases:

- `v0.7.1`–`v0.7.10`: input normalization, configuration metadata, discovery
  diagnostics, and structured failure reporting.
- `v0.8.1`–`v0.8.10`: deterministic candidate selection, shortcut safety,
  release validation, and final cross-version verification.

The `.0` versions record the two series baselines and do not count toward the
20 numbered increments. Every version is a separate commit and annotated tag.
The local gate runs Windows PowerShell 5.1 and PowerShell 7 tests before each
push; the final version also requires a clean tagged-tree check and successful
GitHub Actions jobs.

## v0.7 — diagnostics and input quality

- `v0.7.0`: record the scope and compatibility policy.
- `v0.7.1`: centralize bounded semantic-version reads.
- `v0.7.2`: avoid retrying deterministic oversized-file failures.
- `v0.7.3`: normalize Chromium bypass tokens consistently.
- `v0.7.4`: add non-secret launcher configuration metadata.
- `v0.7.5`: centralize safe proxy endpoint display formatting.
- `v0.7.6`: add detailed discovery-attempt reporting.
- `v0.7.7`: expose discovery diagnostics from status JSON.
- `v0.7.8`: add stable launcher/proxy error codes.
- `v0.7.9`: cover structured failure paths in offline tests.
- `v0.7.10`: close the first series with release documentation.

## v0.8 — deterministic operations and release quality

- `v0.8.0`: record the second-series scope.
- `v0.8.1`: make candidate ordering deterministic.
- `v0.8.2`: harden probe-target normalization and IPv6 coverage.
- `v0.8.3`: add explicit shortcut-name validation.
- `v0.8.4`: make shortcut removal dry-run output structured.
- `v0.8.5`: strengthen release-manifest root and output boundaries.
- `v0.8.6`: expand workflow policy checks.
- `v0.8.7`: add a repository health summary script.
- `v0.8.8`: extend cross-version regression coverage.
- `v0.8.9`: verify release metadata and remote refs offline.
- `v0.8.10`: finalize documentation, receipt, manifest, and formal release.
