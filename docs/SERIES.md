# Windows launcher release index

Each series is a focused change set with ten independently versioned increments. A scenario-only patch extends executable coverage, not the runtime feature count. The list grows with the tagged tree. See [testing](TESTING.md) for the complete suite and [the changelog](../CHANGELOG.md) for individual changes. Run a group with `.\tests\Test-Scenarios.ps1 -Series 82`, or add `-CaseNumber 1` for a single example.

| Series | Area | Focus | Cases |
| ---: | --- | --- | --- |
| 82 | [windows-switches](RELEASE-82.0.1.md) | Fix proxy switch detection in raw Windows argument strings | [tests](../tests/scenarios/082-windows-switches.ps1) |
| 83 | [json-arguments](RELEASE-83.0.1.md) | Fix host-dependent JSON argument parsing | [tests](../tests/scenarios/083-json-arguments.ps1) |
| 84 | [settings-grammar](RELEASE-84.0.1.md) | Fix ambiguous and host-specific settings documents | [tests](../tests/scenarios/084-settings-grammar.ps1) |
| 85 | [bounded-files](RELEASE-85.0.1.md) | Fix size checks and decoding on the same opened file | [tests](../tests/scenarios/085-bounded-files.ps1) |
| 86 | [argument-list](RELEASE-86.0.1.md) | Load structured startup arguments from launcher settings | [tests](../tests/scenarios/086-argument-list.ps1) |
| 87 | [command-budget](RELEASE-87.0.1.md) | Validate the full Windows command line before starting the process | [tests](../tests/scenarios/087-command-budget.ps1) |
| 88 | [numeric-endpoints](RELEASE-88.0.1.md) | Restrict numeric host parsing to dotted decimal | [tests](../tests/scenarios/088-numeric-endpoints.ps1) |
| 89 | [dns-labels](RELEASE-89.0.1.md) | Validate proxy DNS labels before constructing a URI | [tests](../tests/scenarios/089-dns-labels.ps1) |
| 90 | [connect-targets](RELEASE-90.0.1.md) | Apply hostname validation to CONNECT probe destinations | [tests](../tests/scenarios/090-connect-targets.ps1) |
| 91 | [bypass-input](RELEASE-91.0.1.md) | Fix invisible control characters in Chromium bypass settings | [tests](../tests/scenarios/091-bypass-input.ps1) |
| 92 | [config-snapshot](RELEASE-92.0.1.md) | Read settings and their origin in one pass | [tests](../tests/scenarios/092-config-snapshot.ps1) |
| 93 | [offline-check](RELEASE-93.0.1.md) | Inspect a profile without discovery, process queries or network traffic | [tests](../tests/scenarios/093-offline-check.ps1) |
| 94 | [config-issues](RELEASE-94.0.1.md) | Classify file, parsing and field problems in offline status | [tests](../tests/scenarios/094-config-issues.ps1) |
| 95 | [argument-preview](RELEASE-95.0.1.md) | Show which Chromium settings would be injected without printing argv | [tests](../tests/scenarios/095-argument-preview.ps1) |
| 96 | [profile-warnings](RELEASE-96.0.1.md) | Identify conflicting and ineffective profile options | [tests](../tests/scenarios/096-profile-warnings.ps1) |
| 97 | [configuration-guidance](RELEASE-97.0.1.md) | Explain how to correct invalid profiles | [tests](../tests/scenarios/097-configuration-guidance.ps1) |
| 98 | [bypass-environment](RELEASE-98.0.1.md) | Fix unsafe control characters in inherited bypass entries | [tests](../tests/scenarios/098-bypass-environment.ps1) |
| 99 | [bypass-summary](RELEASE-99.0.1.md) | Report broad NO_PROXY settings without listing private domains | [tests](../tests/scenarios/099-bypass-summary.ps1) |
| 100 | [additional-no-proxy](RELEASE-100.0.1.md) | Add profile-specific bypass rules to the child environment | [tests](../tests/scenarios/100-additional-no-proxy.ps1) |
| 101 | [bypass-overrides](RELEASE-101.0.1.md) | Support per-launch NO_PROXY additions and explicit clearing | [tests](../tests/scenarios/101-bypass-overrides.ps1) |
| 102 | [candidate-merge](RELEASE-102.0.1.md) | Fix candidate metadata leaking across independent discovery calls | [tests](../tests/scenarios/102-candidate-merge.ps1) |
| 103 | [windows-inventory](RELEASE-103.0.1.md) | Fix disabled and malformed Windows proxy settings participating in discovery | [tests](../tests/scenarios/103-windows-inventory.ps1) |
| 104 | [clash-settings](RELEASE-104.0.1.md) | Read unambiguous Clash listener definitions across line-ending formats | [tests](../tests/scenarios/104-clash-settings.ps1) |
| 105 | [listener-input](RELEASE-105.0.1.md) | Fix one malformed TCP record discarding an entire listener snapshot | [tests](../tests/scenarios/105-listener-input.ps1) |
| 106 | [owner-evidence](RELEASE-106.0.1.md) | Fix process lookup failures obscuring later candidates | [tests](../tests/scenarios/106-owner-evidence.ps1) |
| 107 | [source-selection](RELEASE-107.0.1.md) | Let users select a single source for automatic discovery | [tests](../tests/scenarios/107-source-selection.ps1) |
| 108 | [selection-cap](RELEASE-108.0.1.md) | Fix discovery limits applying to reports but not automatic selection | [tests](../tests/scenarios/108-selection-cap.ps1) |
| 109 | [report-budget](RELEASE-109.0.1.md) | Limit the time spent scheduling discovery report probes | [tests](../tests/scenarios/109-report-budget.ps1) |
| 110 | [selection-budget](RELEASE-110.0.1.md) | Share a scheduling deadline between Auto selection and its optional report | [tests](../tests/scenarios/110-selection-budget.ps1) |
| 111 | [owner-path-policy](RELEASE-111.0.1.md) | Offer stricter local selection that requires matching process paths | [tests](../tests/scenarios/111-owner-path-policy.ps1) |
| 112 | [discovery-coverage](RELEASE-112.0.1.md) | Fix the compatibility of bounded rejection totals and expose inventory coverage | [tests](../tests/scenarios/112-discovery-coverage.ps1) |
| 113 | [http-status](RELEASE-113.0.1.md) | Fix HTTP CONNECT response classification and status-line parsing | [tests](../tests/scenarios/113-http-status.ps1) |
| 114 | [http-head](RELEASE-114.0.1.md) | Fix truncated CONNECT replies being accepted after only a status line | [tests](../tests/scenarios/114-http-head.ps1) |
| 115 | [http-interim](RELEASE-115.0.1.md) | Process provisional HTTP responses before a final CONNECT reply | [tests](../tests/scenarios/115-http-interim.ps1) |
| 116 | [http-fields](RELEASE-116.0.1.md) | Validate response field boundaries without logging proxy headers | [tests](../tests/scenarios/116-http-fields.ps1) |
| 117 | [socks-method](RELEASE-117.0.1.md) | Explain SOCKS5 greeting results without attempting authentication | [tests](../tests/scenarios/117-socks-method.ps1) |
| 118 | [probe-phases](RELEASE-118.0.1.md) | Make transport failures and the limits of successful probes explicit | [tests](../tests/scenarios/118-probe-phases.ps1) |
| 119 | [probe-reporting](RELEASE-119.0.1.md) | Carry transport scope and timing through status, reports and validation output | [tests](../tests/scenarios/119-probe-reporting.ps1) |
| 120 | [connect-disposition](RELEASE-120.0.1.md) | Explain HTTP CONNECT outcomes without exposing gateway messages | [tests](../tests/scenarios/120-connect-disposition.ps1) |
| 121 | [error-precedence](RELEASE-121.0.1.md) | Fix launcher issues being classified as unrelated proxy failures | [tests](../tests/scenarios/121-error-precedence.ps1) |
| 122 | [diagnostic-endpoint](RELEASE-122.0.1.md) | Fix ambiguous diagnostic endpoint authorities before URI normalization | [tests](../tests/scenarios/122-diagnostic-endpoint.ps1) |
| 123 | [curl-results](RELEASE-123.0.1.md) | Explain curl failures without publishing stderr or response bodies | [tests](../tests/scenarios/123-curl-results.ps1) |
| 124 | [route-verdict](RELEASE-124.0.1.md) | Fix skipped diagnostic routes being counted as failed network requests | [tests](../tests/scenarios/124-route-verdict.ps1) |
| 125 | [diagnostic-routes](RELEASE-125.0.1.md) | Let users test only a direct or only a proxied endpoint route | [tests](../tests/scenarios/125-diagnostic-routes.ps1) |
| 126 | [process-snapshot](RELEASE-126.0.1.md) | Fix CIM process lookup failures hiding network diagnostics | [tests](../tests/scenarios/126-process-snapshot.ps1) |
| 127 | [diagnostic-request](RELEASE-127.0.1.md) | Offer HEAD diagnostics alongside synthetic POST and verify curl request construction | [tests](../tests/scenarios/127-diagnostic-request.ps1) |
| 128 | [diagnostic-timing](RELEASE-128.0.1.md) | Retain other route results when the diagnostic client fails | [tests](../tests/scenarios/128-diagnostic-timing.ps1) |
| 129 | [diagnostic-selection](RELEASE-129.0.1.md) | Choose the CONNECT target and reuse launcher discovery policy in diagnostics | [tests](../tests/scenarios/129-diagnostic-selection.ps1) |
| 130 | [shareable-diagnostic](RELEASE-130.0.1.md) | Provide a shareable diagnostic summary without machine or endpoint identifiers | [tests](../tests/scenarios/130-shareable-diagnostic.ps1) |
| 131 | [diagnostic-errors](RELEASE-131.0.1.md) | Return structured input errors from the JSON diagnostic command | [tests](../tests/scenarios/131-diagnostic-errors.ps1) |
| 132 | [executable-path](RELEASE-132.0.1.md) | Fix path disclosure and unsafe executable lookup in explicit app selection | [tests](../tests/scenarios/132-executable-path.ps1) |
| 133 | [app-discovery](RELEASE-133.0.1.md) | Fix missing installation roots and validate registered application paths | [tests](../tests/scenarios/133-app-discovery.ps1) |
| 134 | [shortcut-directory](RELEASE-134.0.1.md) | Support non-desktop shortcut locations with literal Windows filename checks | [tests](../tests/scenarios/134-shortcut-directory.ps1) |
| 135 | [backup-inventory](RELEASE-135.0.1.md) | Fix shortcut backup lists including unrelated files and missing previews | [tests](../tests/scenarios/135-backup-inventory.ps1) |
| 136 | [install-preview](RELEASE-136.0.1.md) | Return verified creation and no-write preview results as JSON | [tests](../tests/scenarios/136-install-preview.ps1) |
| 137 | [shortcut-identity](RELEASE-137.0.1.md) | Explain shortcut ownership without exposing command lines | [tests](../tests/scenarios/137-shortcut-identity.ps1) |
| 138 | [staged-shortcut](RELEASE-138.0.1.md) | Verify a staged Windows shortcut before publishing it | [tests](../tests/scenarios/138-staged-shortcut.ps1) |
| 139 | [shortcut-archive](RELEASE-139.0.1.md) | Offer reversible removal of a verified project shortcut | [tests](../tests/scenarios/139-shortcut-archive.ps1) |
| 140 | [startup-observation](RELEASE-140.0.1.md) | Use the launched process handle and a monotonic startup deadline | [tests](../tests/scenarios/140-startup-observation.ps1) |
| 141 | [shareable-status](RELEASE-141.0.1.md) | Create a minimal status report for support requests | [tests](../tests/scenarios/141-shareable-status.ps1) |
| 142 | [package-map](RELEASE-142.0.1.md) | Share explicit portable file mappings between packaging and verification | [tests](../tests/scenarios/142-package-map.ps1) |
| 143 | [zip-inventory](RELEASE-143.0.1.md) | Validate the portable ZIP directory without extraction | [tests](../tests/scenarios/143-zip-inventory.ps1) |
| 144 | [zip-content](RELEASE-144.0.1.md) | Check bounded decompression against the source payload | [tests](../tests/scenarios/144-zip-content.ps1) |
| 145 | [verify-package](RELEASE-145.0.1.md) | Verify a Windows ZIP against a trusted source copy | [tests](../tests/scenarios/145-verify-package.ps1) |
| 146 | [publish-zip](RELEASE-146.0.1.md) | Stage and verify a portable build before revealing its final name | [tests](../tests/scenarios/146-publish-zip.ps1) |
| 147 | [manifest-root](RELEASE-147.0.1.md) | Validate the manifest root and share the bounded version reader | [tests](../tests/scenarios/147-manifest-root.ps1) |
| 148 | [manifest-inventory](RELEASE-148.0.1.md) | Cover hidden source files and bind hashes to the measured stream | [tests](../tests/scenarios/148-manifest-inventory.ps1) |
| 149 | [manifest-publish](RELEASE-149.0.1.md) | Prevent a manifest output from overwriting unrelated data | [tests](../tests/scenarios/149-manifest-publish.ps1) |
| 150 | [manifest-delta](RELEASE-150.0.1.md) | Compare inventories without opening any filenames from a reference | [tests](../tests/scenarios/150-manifest-delta.ps1) |
| 151 | [verify-source](RELEASE-151.0.1.md) | Verify a complete exported source directory against a release manifest | [tests](../tests/scenarios/151-verify-source.ps1) |
| 152 | [profile-metadata](RELEASE-152.0.1.md) | Fix metadata for hidden and vanishing configuration files | [tests](../tests/scenarios/152-profile-metadata.ps1) |
| 153 | [profile-diff](RELEASE-153.0.1.md) | Compare resolved configuration settings without returning their values | [tests](../tests/scenarios/153-profile-diff.ps1) |
| 154 | [compare-cli](RELEASE-154.0.1.md) | Add offline profile comparison to the status command | [tests](../tests/scenarios/154-compare-cli.ps1) |
| 155 | [warning-advice](RELEASE-155.0.1.md) | Pair offline warning codes with concrete remediation hints | [tests](../tests/scenarios/155-warning-advice.ps1) |
| 156 | [config-exit](RELEASE-156.0.1.md) | Allow automation to fail on invalid settings, warnings or setting drift | [tests](../tests/scenarios/156-config-exit.ps1) |
| 157 | [render-command](RELEASE-157.0.1.md) | Fix meaningful whitespace loss and share the process argument renderer | [tests](../tests/scenarios/157-render-command.ps1) |
| 158 | [offline-plan](RELEASE-158.0.1.md) | Preview the launch command without looking up an app or opening a connection | [tests](../tests/scenarios/158-offline-plan.ps1) |
| 159 | [no-proxy-budget](RELEASE-159.0.1.md) | Detect oversized merged NO_PROXY values without truncating bypass rules | [tests](../tests/scenarios/159-no-proxy-budget.ps1) |
| 160 | [bypass-sources](RELEASE-160.0.1.md) | Select which existing NO_PROXY rules to inherit | [tests](../tests/scenarios/160-bypass-sources.ps1) |
| 161 | [inheritance-cli](RELEASE-161.0.1.md) | Control bypass inheritance in both runtime commands | [tests](../tests/scenarios/161-inheritance-cli.ps1) |
| 162 | [profile-inheritance](RELEASE-162.0.1.md) | Persist NO_PROXY source selection in a profile | [tests](../tests/scenarios/162-profile-inheritance.ps1) |
| 163 | [profile-discovery](RELEASE-163.0.1.md) | Persist discovery scope, scheduling budget and candidate cap | [tests](../tests/scenarios/163-profile-discovery.ps1) |
| 164 | [profile-owner](RELEASE-164.0.1.md) | Apply the same owner-path requirement in profiles and runtime checks | [tests](../tests/scenarios/164-profile-owner.ps1) |
| 165 | [status-origin](RELEASE-165.0.1.md) | Fix profile origin reporting when files change during validation | [tests](../tests/scenarios/165-status-origin.ps1) |
| 166 | [plan-warnings](RELEASE-166.0.1.md) | Explain the effective launch settings after command-line overrides | [tests](../tests/scenarios/166-plan-warnings.ps1) |
| 167 | [profile-schema](RELEASE-167.0.1.md) | Provide an editor schema and a complete copyable profile | [tests](../tests/scenarios/167-profile-schema.ps1) |
| 168 | [profile-shortcut](RELEASE-168.0.1.md) | Encode an explicit profile in a canonical shortcut command | [tests](../tests/scenarios/168-profile-shortcut.ps1) |
| 169 | [install-profile](RELEASE-169.0.1.md) | Create independent Windows shortcuts for selected profiles | [tests](../tests/scenarios/169-install-profile.ps1) |
| 170 | [backup-details](RELEASE-170.0.1.md) | Inspect individual shortcut backup slots and their digests | [tests](../tests/scenarios/170-backup-details.ps1) |
| 171 | [restore-shortcut](RELEASE-171.0.1.md) | Restore a recognized shortcut command from an archived slot | [tests](../tests/scenarios/171-restore-shortcut.ps1) |
| 172 | [diagnostic-profile](RELEASE-172.0.1.md) | Use the same explicit proxy profile in connectivity diagnostics | [tests](../tests/scenarios/172-diagnostic-profile.ps1) |
| 173 | [remote-privacy](RELEASE-173.0.1.md) | Fix repository health reports that could print credentials from Git URLs | [tests](../tests/scenarios/173-remote-privacy.ps1) |
| 174 | [checkout-health](RELEASE-174.0.1.md) | Make checkout health distinguish local refs, root validity and origin state | [tests](../tests/scenarios/174-checkout-health.ps1) |
| 175 | [offline-contract](RELEASE-175.0.1.md) | Check offline JSON shapes and values across PowerShell engines | [tests](../tests/scenarios/175-offline-contract.ps1) |
| 176 | [scenario-index](RELEASE-176.0.1.md) | Audit release notes against executable scenarios without running test code | [tests](../tests/scenarios/176-scenario-index.ps1) |
| 177 | [scenario-evidence](RELEASE-177.0.1.md) | Require version-matched test counts from each release-gate host | [tests](../tests/scenarios/177-scenario-evidence.ps1) |
| 178 | [plan-errors](RELEASE-178.0.1.md) | Catch impossible command sizes during offline checks and give safe next steps | [tests](../tests/scenarios/178-plan-errors.ps1) |
| 179 | [portable-recipes](RELEASE-179.0.1.md) | Test documented workflows from a clean portable extraction | [tests](../tests/scenarios/179-portable-recipes.ps1) |
| 180 | [manifest-pin](RELEASE-180.0.1.md) | Verify an optional trusted file digest before decoding a release manifest | [tests](../tests/scenarios/180-manifest-pin.ps1) |
| 181 | [delivery-integrity](RELEASE-181.0.1.md) | Connect release-gate evidence to the files shipped in the portable ZIP | [tests](../tests/scenarios/181-delivery-integrity.ps1) |
