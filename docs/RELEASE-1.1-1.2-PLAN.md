# Release plan: v1.1 and v1.2

This round follows the `v1.0.12` CI compatibility hotfix. Before opening the
round, `git fetch upstream --prune` was run again; `upstream/main` remains
`2e91fe4af33b40e42eb12eec076d91963779f20b`. The upstream repository stays
read-only and releases continue on the personal fork.

The round contains 20 numbered incremental releases:

- `v1.1.1`–`v1.1.10`: proxy transport semantics, error contracts, and status
  correctness.
- `v1.2.1`–`v1.2.10`: discovery regression depth, configuration compatibility,
  and release/tooling quality.

The `.0` versions are series baselines and do not count toward the 20 numbered
increments. Every numbered increment is a separate tested commit, annotated
tag, and fork push. Historical CI failures remain unchanged; CI-only fixes use
new hotfix tags.

## v1.1 — transport semantics and status correctness

- `v1.1.0`: open the transport/status maintenance series.
- `v1.1.1`: preserve the HTTPS scheme in Windows proxy settings.
- `v1.1.2`: canonicalize TLS server names, including IPv6 literals.
- `v1.1.3`: expose transport scheme metadata without breaking protocol fields.
- `v1.1.4`: classify stable transport error codes in launcher results.
- `v1.1.5`: add configuration metadata error codes.
- `v1.1.6`: report status configuration error codes.
- `v1.1.7`: make `-SkipAppCheck` healthy semantics explicit and correct.
- `v1.1.8`: expose canonical selected-candidate identity in status.
- `v1.1.9`: add stable discovery summary fields for automation.
- `v1.1.10`: close the series with documentation and verification evidence.

## v1.2 — regression depth and release quality

- `v1.2.0`: open the discovery/regression series.
- `v1.2.1`: cover HTTP authentication rejection fixtures.
- `v1.2.2`: cover SOCKS5 authentication-required fixtures.
- `v1.2.3`: add isolated Windows proxy-server entry parsing.
- `v1.2.4`: make NO_PROXY token output deterministic and explicitly reported.
- `v1.2.5`: add status health-scope metadata.
- `v1.2.6`: strengthen manifest opt-in timestamp coverage.
- `v1.2.7`: add release metadata checks for annotated tags.
- `v1.2.8`: strengthen workflow required-job checks.
- `v1.2.9`: add cross-version JSON contract regression checks.
- `v1.2.10`: close the round with final gate, Actions, and release evidence.
