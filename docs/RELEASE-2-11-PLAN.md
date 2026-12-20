# Release plan: v2.0.0–v11.0.10

This is the next maintenance program after the verified `v1.3.20` release.
The upstream repository remains read-only at the latest fetched
`2e91fe4af33b40e42eb12eec076d91963779f20b`; all work is published to the
personal fork. Each `.0.0` tag opens one major series. Each `.0.1`–`.0.10`
increment is a separate narrow change with dual Windows PowerShell testing, an
annotated tag, and a fork push.

Every series contains ten focused increments:

## v2.0 — configuration and input contracts

1. `v2.0.1` strict configuration key inventory; `v2.0.2` duplicate-key detection.
2. `v2.0.3` bounded string normalization; `v2.0.4` integer range diagnostics.
3. `v2.0.5` proxy URL canonicalization tests; `v2.0.6` probe-target IPv6 tests.
4. `v2.0.7` safe config error redaction; `v2.0.8` config metadata schema tests.
5. `v2.0.9` launcher example contract; `v2.0.10` series gate and documentation.

## v3.0 — proxy protocol and discovery

1. `v3.0.1` HTTP CONNECT response parsing; `v3.0.2` SOCKS5 greeting parsing.
2. `v3.0.3` TLS server-name edge cases; `v3.0.4` timeout error taxonomy.
3. `v3.0.5` listener parser fixtures; `v3.0.6` owner-evidence boundaries.
4. `v3.0.7` candidate deduplication; `v3.0.8` discovery ordering contract.
5. `v3.0.9` discovery limits; `v3.0.10` series gate and documentation.

## v4.0 — launcher and process safety

1. `v4.0.1` Windows argument quoting corpus; `v4.0.2` JSON argument parity.
2. `v4.0.3` child environment isolation; `v4.0.4` process wait diagnostics.
3. `v4.0.5` shortcut path safety; `v4.0.6` backup collision handling.
4. `v4.0.7` Chromium bypass validation; `v4.0.8` launch result schema.
5. `v4.0.9` WhatIf behavior; `v4.0.10` series gate and documentation.

## v5.0 — status, diagnose, and observability

1. `v5.0.1` status health-scope contract; `v5.0.2` status error contract.
2. `v5.0.3` diagnose endpoint metadata; `v5.0.4` safe proxy identity fields.
3. `v5.0.5` discovery summary fields; `v5.0.6` NO_PROXY summary fields.
4. `v5.0.7` timestamp serialization; `v5.0.8` compact output stability.
5. `v5.0.9` JSON schema path parity; `v5.0.10` series gate and documentation.

## v6.0 — manifest and release integrity

1. `v6.0.1` manifest path rules; `v6.0.2` ordinal file ordering.
2. `v6.0.3` canonical digest fixtures; `v6.0.4` generated timestamp rules.
3. `v6.0.5` tag subject contract; `v6.0.6` tag-to-HEAD contract.
4. `v6.0.7` release metadata JSON; `v6.0.8` artifact hash inventory.
5. `v6.0.9` clean-tree gate; `v6.0.10` series gate and documentation.

## v7.0 — GitHub Actions policy

1. `v7.0.1` required job graph; `v7.0.2` read-only permissions.
2. `v7.0.3` timeout policy; `v7.0.4` concurrency policy.
3. `v7.0.5` checkout depth policy; `v7.0.6` shell policy.
4. `v7.0.7` unsafe trigger detection; `v7.0.8` workflow text bounds.
5. `v7.0.9` hosted-run evidence format; `v7.0.10` series gate and documentation.

## v8.0 — repository provenance and maintenance

1. `v8.0.1` origin/upstream URL reporting; `v8.0.2` divergence reporting.
2. `v8.0.3` tag inventory; `v8.0.4` clean-tree reporting.
3. `v8.0.5` upstream fetch record; `v8.0.6` fork-only publication guard.
4. `v8.0.7` bounded repository scans; `v8.0.8` health JSON parity.
5. `v8.0.9` maintenance report format; `v8.0.10` series gate and documentation.

## v9.0 — portability and compatibility

1. `v9.0.1` PowerShell 5.1 parser coverage; `v9.0.2` PowerShell 7 parser coverage.
2. `v9.0.3` culture-independent sorting; `v9.0.4` newline normalization.
3. `v9.0.5` Windows path separators; `v9.0.6` UTF-8/BOM handling.
4. `v9.0.7` optional command behavior; `v9.0.8` CI checkout behavior.
5. `v9.0.9` cross-host JSON replay; `v9.0.10` series gate and documentation.

## v10.0 — documentation and user ergonomics

1. `v10.0.1` README command matrix; `v10.0.2` configuration examples.
2. `v10.0.3` troubleshooting decision tree; `v10.0.4` error-code reference.
3. `v10.0.5` release verification guide; `v10.0.6` rollback guidance.
4. `v10.0.7` Chinese/English parity; `v10.0.8` safe-output examples.
5. `v10.0.9` documentation consistency gate; `v10.0.10` series gate and documentation.

## v11.0 — final integration and delivery

1. `v11.0.1` end-to-end offline flow; `v11.0.2` live-safe flow boundaries.
2. `v11.0.3` final schema inventory; `v11.0.4` final manifest inventory.
3. `v11.0.5` final CI policy inventory; `v11.0.6` final provenance inventory.
4. `v11.0.7` reproducibility receipt; `v11.0.8` release artifact receipt.
5. `v11.0.9` final dual-host gate; `v11.0.10` final GitHub Release evidence.

No test result is interpreted as proof that an Antigravity account, OAuth
session, model service, or external proxy provider is available.
