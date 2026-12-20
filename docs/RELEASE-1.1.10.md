# v1.1.10 verification record

The v1.1 transport/status series was completed after another upstream fetch.
`upstream/main` remained `2e91fe4af33b40e42eb12eec076d91963779f20b`; no new
upstream code was available to merge.

Included improvements:

- Preserved and normalized HTTPS proxy schemes and TLS server names.
- Added transport-scheme metadata and stable TLS/TCP/timeout error codes.
- Added configuration/status error codes and proxy-only health semantics.
- Added canonical selected-proxy identity and discovery summary fields.

The series was validated under Windows PowerShell 5.1 and PowerShell 7 before
each numbered commit. The final round gate also runs workflow policy,
clean-tree, tag, manifest, and GitHub Actions checks.
