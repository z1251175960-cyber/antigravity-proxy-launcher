# Testing and release verification

Use a full Git checkout with tags on Windows. The suite uses Windows PowerShell 5.1, PowerShell 7, Git, Windows curl, WScript.Shell and the .NET Framework C# compiler. There is no dependency download, test account or Antigravity installation requirement.

## Isolated regression tests

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
```

The default tests do not require an external proxy or a public endpoint. They use OS-assigned loopback ports, private temporary directories and a short-lived test executable. The executable is compiled from [LauncherProbe.cs](../tests/fixtures/LauncherProbe.cs); the real application is neither launched nor stopped. It reports its PID, argument boundaries and selected process-only environment checks. Temporary shortcuts stay outside the Desktop. The desktop installer is only previewed with a unique filename.

Focused tests under `tests/` can also run separately:

- `Test-LauncherArguments.ps1` and `Test-InputValidation.ps1` exercise real child startup, JSON shape and precedence, invalid configuration and redacted errors.
- `Test-Discovery.ps1` verifies listener ownership using both Windows APIs, plus controlled IPv4, IPv6, Windows registry and Clash settings.
- `Test-Protocols.ps1` and `Test-Resolution.ps1` check actual request bytes, partial replies, deadlines, rejection evidence and handshake counts. A denied raw IPv6 loopback control is reported separately as a skip; application assertions are not swallowed.
- `Test-Diagnostics.ps1` counts direct requests and proxy CONNECT requests with `NO_PROXY=*`. The test repeats both routes under a UTF-8 console encoding with a BOM to catch Windows PowerShell stdin differences. The plaintext targets deliberately do not complete TLS; no certificate validation is disabled.
- `Test-Shortcuts.ps1`, `Test-ReleaseManifest.ps1`, `Test-LauncherPackage.ps1` and `Test-WorkflowPolicy.ps1` cover Windows shortcut round-trips, exact UTF-8 bytes, an unpacked Windows package and negative workflow cases.
- `Test-ReleaseTags.ps1` creates a private temporary Git repository without a remote. It tests a valid annotated tag, missing and stale tags, a flattened tag, an incorrect subject and an alias with a mismatched internal tag name. Run without Git directory or index overrides.

## Targeted Windows scenarios

The [release index](SERIES.md) links features to executable cases. Run all of them with `.\tests\Test-Scenarios.ps1`, or choose `-Series 82 -CaseNumber 1` to reproduce just one change. `-AsJson` returns the exact case IDs, assertion count and PowerShell version. Empty selections and cases that execute no assertions are failures. The normal launcher suite runs these tests as well.

## Optional live proxy check

```powershell
pwsh.exe -NoProfile -File .\tests\Test-LiveProxy.ps1
```

Alternatively add `-Live` to the main suite. This may send HTTP CONNECT via an installed proxy. Absence of a supported proxy is a visible skip; subsequent assertions fail normally. Neither the offline suite nor this check validates account access, OAuth, model availability or the external provider.

## Release gate

```powershell
$version = (Get-Content .\VERSION -Raw).Trim()
$destination = Join-Path $env:TEMP "launcher-$version-manifest.json"
.\scripts\Test-Workflow.ps1
.\scripts\Test-Documentation.ps1 -ExpectedVersion $version -AsJson
.\scripts\Test-Release.ps1 -ExpectedVersion $version -RunBothPowerShell -RequireCleanTree -ManifestPath $destination -AsJson
```

For a tagged checkout also pass `-VerifyTag -TagName "v$version"`. The tag must be annotated, point at HEAD and have subject `Release vX.Y.Z`. The gate checks Git diffs and cleanliness, workflow policy, the two regression suites, cross-host JSON shape and key values, documentation, and manifest bytes. The Windows workflow verifies HEAD against the event SHA and verifies the actual tag on tag pushes. It requires the internal tag name to equal the release ref and the direct target to be HEAD. `verifiedTagObject` identifies the annotation; `verifiedCommit` identifies its target. Compare those two values with the first and second lines of `git ls-remote origin "refs/tags/v$version" "refs/tags/v$version^{}"` respectively. Do not replace an annotated ref with a commit if checkout fails.

`New-ReleaseManifest.ps1` inventories raw checkout bytes. Its schema-2 `contentSha256` covers the ordered file list; `manifestSha256` in the gate covers the whole serialized file, including the checkout folder name. The default output is compact UTF-8 without BOM, with one LF. `-IncludeGeneratedAtUtc` is for non-deterministic exports only. Use a new JSON output path outside the checkout. An identical report is reused without writing. Changed reports, including new timestamps, require a different filename. Different line-ending settings or edits to checkout bytes can change the content digest even at the same commit.

## Portable distribution

```powershell
$version = (Get-Content .\VERSION -Raw).Trim()
.\scripts\New-LauncherPackage.ps1 -OutputPath "..\antigravity-proxy-launcher-v$version-windows.zip" -AsJson
```

The builder writes a new ZIP from a fixed 12-file list, never an existing file. It omits local settings, the fixed-port VBS installer, developer utilities, tests and historical release notes. The ZIP checksum refers to the distributed archive, not the full source inventory. Its payload is verified byte for byte against the source, then the extracted launcher and status scripts run with a loopback fixture.

### Check a portable download

From the matching **trusted full source** (use the source ZIP attached to the same release to match line endings), run:

```powershell
.\scripts\Test-LauncherPackage.ps1 -Path .\windows.zip -ExpectedSha256 $trustedHash -AsJson
```

Use a trusted SHA-256 value, not one calculated from the download itself. Without a pin the command still compares all 12 payload files to your source. It does not run or extract archive entries. This is a format and integrity check, not an authenticity signature or a general-purpose ZIP scanner.

### Verify source contents

In a trusted matching checkout run `.\scripts\Test-ReleaseManifest.ps1 -Root .\unpacked-source -ManifestPath .\release-manifest.json -AsJson`. A valid report has `valid: true`. Use `-RequireMatch` to fail a build on drift, and `-IncludePaths` only if the relative filenames can safely be disclosed. Use a trusted reference outside the tree, or its reserved name `release-manifest.json`. The report covers the file inventory and VERSION, not signatures, the root folder name or the optional timestamp.

Excluded from the inventory: Git metadata, output directories, reparse points, launcher.local.json, release-manifest.json, .env and .env.* files, shortcuts, .bak and numbered .bak backups, and .test.vbs files. Other hidden files are inventoried. Use a fresh export, not a working folder containing private files.

### Source inventory and cross-host evidence

Use `.\scripts\Test-ScenarioIndex.ps1 -AsJson` to audit the executable series and their release notes. The release gate compares the index with scenario counts emitted by each host and requires both the original runtime contract and the offline configuration, comparison and launch-plan checks. This does not imply one GitHub Actions run per tag. See `scenarioIndex` and `scenarioEvidence` in the gate result.

For either verifier, `-Root` defaults to the parent of the script directory, not the current working directory. The suite also starts the host with `-File` from an unrelated directory and omits `-Root`. This catches parameter-binding failures that an in-process call with an explicit root cannot detect.

An increment `M.0.N` checks up to case N in group M (1–10). A subsequent maintenance release with a nonzero middle number must have its own changelog entry and release note with the exact line `Scenario baseline: vM.0.10` (replace M with the major version). The index then requires all ten cases from that group and every preceding group, retaining the actual maintenance version in the test evidence. Maintenance notes do not add to the scenario count.

You can add `-ExpectedSha256 $trustedManifestFileHash` to `Test-ReleaseManifest.ps1` to check the report bytes before reading the inventory. Get the **file** hash of release-manifest.json from a trusted source; do not use the contentSha256 field. A pin checks the exact bytes, not the publisher. The manifest packed with a release describes the contents of its attached `*-source.zip` after extraction, not the 12-file portable ZIP, the GitHub auto-generated archives or an arbitrary checkout with different line endings.

### Comparing the two packages

`portableContentSha256` hashes the actual portable payload, independent of ZIP compression metadata. The input is the same UTF-8 `path|bytes|UPPERCASE_SHA256` row format with one LF per row as schema 2, restricted to the 12 ordinally sorted target names. The source `docs/WINDOWS.md` maps to the portable `README.md`. Compare the gate, builder and package verifier only when their **source bytes** match. A source export and a local checkout can have different line endings. Use the separately published ZIP digest to verify a download.
