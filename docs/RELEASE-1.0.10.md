# v1.0.10 verification record

The v1.0 stable-operations series closes the next ten incremental releases on
2026-12-20. Immediately before this final change, `git fetch upstream --prune`
reported `upstream/main` at
`2e91fe4af33b40e42eb12eec076d91963779f20b`; no upstream update was pending.

## Included changes

- Versioned JSON result and error envelopes for automation-safe launcher,
  status, and diagnosis output.
- Explicit diagnosis proxy timeout control and an optional status app-check
  skip.
- Canonical configuration paths and upstream/origin divergence reporting.
- Workflow checkout-depth and trigger policy checks.
- Deterministic schema-2 release manifests with a content digest.
- Cross-version release-gate mode for Windows PowerShell 5.1 and PowerShell 7.

## Final verification command

```powershell
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 `
  -ExpectedVersion 1.0.10 -RequireCleanTree -VerifyTag -RunBothPowerShell `
  -ManifestPath E:\codexpro\output\antigravity-proxy-launcher-v1.0.10-20261220\release-manifest.json
```

The gate also runs `git diff --check`, the workflow policy check, and the
repository-relative manifest boundary checks. Passing this gate verifies local
launcher artifacts only; it is not a claim about Antigravity account, OAuth,
model, or external-provider availability.
