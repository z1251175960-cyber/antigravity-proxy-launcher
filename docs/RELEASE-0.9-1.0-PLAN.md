# Release plan: v0.9 and v1.0

This round follows the `v0.8.11` downstream hotfix. Before editing, the
working tree refreshed `upstream/main`; the upstream repository remains
read-only and releases continue on the personal fork.

The round contains 20 numbered incremental releases:

- `v0.9.1`–`v0.9.10`: proxy transport correctness, bounded discovery, and
  richer diagnostics.
- `v1.0.1`–`v1.0.10`: stable JSON contracts, operational controls, and release
  reproducibility.

The `.0` versions record the two series baselines and do not count toward the
20 numbered increments. Each numbered version is a separate commit and
annotated tag. The narrow change is tested before the commit; the final
version additionally runs both Windows PowerShell versions, workflow policy,
release metadata, and the tagged release gate.

## v0.9 — transport and diagnostics

- `v0.9.0`: open the transport-correctness series.
- `v0.9.1`: validate HTTPS proxy transports with TLS before CONNECT.
- `v0.9.2`: centralize proxy timeout validation across all protocol paths.
- `v0.9.3`: expose protocol and transport details in discovery attempts.
- `v0.9.4`: make discovery timing bounded and measurable.
- `v0.9.5`: retain normalized probe targets in structured results.
- `v0.9.6`: add deterministic candidate identity metadata.
- `v0.9.7`: make listener fallback output empty-safe and diagnosable.
- `v0.9.8`: add configuration metadata for the effective proxy policy.
- `v0.9.9`: strengthen transport regression coverage and negative cases.
- `v0.9.10`: close the transport series with verification documentation.

## v1.0 — stable operations and release contracts

- `v1.0.0`: open the stable operations series.
- `v1.0.1`: add a versioned JSON result schema marker.
- `v1.0.2`: expose an explicit diagnostic proxy timeout control.
- `v1.0.3`: allow status checks to skip optional app discovery.
- `v1.0.4`: report canonical configuration paths in status output.
- `v1.0.5`: add upstream/origin divergence fields to repository health.
- `v1.0.6`: validate workflow checkout and release-gate policy more strictly.
- `v1.0.7`: add a safe structured error envelope for launcher JSON mode.
- `v1.0.8`: make release manifests self-describing and reproducible.
- `v1.0.9`: add cross-version contract checks to the release suite.
- `v1.0.10`: finalize the round and publish the verified release evidence.

The `v1.0.0` baseline is now open after the v0.9 series was closed. The
versioned JSON additions are additive: existing fields and command-line
compatibility remain the default contract.
