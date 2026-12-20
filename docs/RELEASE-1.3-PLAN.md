# Release plan: v1.3.1–v1.3.20

This series starts from the verified `v1.2.20` release. The upstream remains
read-only at `2e91fe4af33b40e42eb12eec076d91963779f20b`; releases continue on
the personal fork. Every numbered increment is a separate tested commit,
annotated tag, and fork push. The `.0` baseline opens the series and is not
counted in the twenty increments.

## Validation and structured output

- `v1.3.1`: preserve detailed protocol failure codes for explicit proxies.
- `v1.3.2`: add structured proxy validation metadata to launcher JSON.
- `v1.3.3`: flatten selected validation fields in status JSON for automation.
- `v1.3.4`: add canonical endpoint metadata to diagnose JSON.
- `v1.3.5`: stabilize probe-target configuration error classification.
- `v1.3.6`: add safe configuration error field context without secrets.
- `v1.3.7`: report injected proxy variable names in launcher JSON only.
- `v1.3.8`: report deterministic NO_PROXY token count in status JSON.
- `v1.3.9`: add owner summary metadata to discovery reports.
- `v1.3.10`: expand listener parser edge-case regression coverage.

## Test, manifest, and CI hardening

- `v1.3.11`: expand JSON argument-list compatibility coverage.
- `v1.3.12`: expand Windows command-line quoting regression coverage.
- `v1.3.13`: strengthen manifest path/newline contract checks.
- `v1.3.14`: strengthen release metadata subject and tag contract checks.
- `v1.3.15`: add workflow concurrency protection.
- `v1.3.16`: add workflow timeout and permission policy checks.
- `v1.3.17`: strengthen repository origin/upstream provenance reporting.
- `v1.3.18`: compare nested JSON contract paths across PowerShell hosts.
- `v1.3.19`: add version/documentation consistency checks and guidance.
- `v1.3.20`: close the series with final gate, Actions, and Release evidence.

No test pass is interpreted as proof that an Antigravity account, OAuth,
model, or external proxy provider is available.
