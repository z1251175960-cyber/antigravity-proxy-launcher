# Release v181.1.0

Scenario baseline: v181.0.10

Windows PowerShell 5.1 can bind a script's default parameters before
`$PSScriptRoot` is populated when invoked with `powershell.exe -File`.
This caused `Test-ScenarioIndex.ps1` and `Test-ReleaseManifest.ps1` to
fail before checking anything if `-Root` was omitted. Both commands now
resolve their own source directory after binding. Explicit paths still work.

To verify the fix, run these from the full source directory. Keep the
reference manifest outside the source directory. It must describe this
exact source export, including line endings.

```powershell
powershell.exe -NoProfile -File .\scripts\Test-ScenarioIndex.ps1 -AsJson
powershell.exe -NoProfile -File .\scripts\Test-ReleaseManifest.ps1 -ManifestPath ..\release-manifest.json -RequireMatch -AsJson
```

The [standalone regression](../tests/Test-ReleaseManifest.ps1) runs the
actual commands from an unrelated directory. The [index tests](../tests/scenarios/176-scenario-index.ps1)
also reject missing, duplicate, partial and cross-series baselines.

This is a tooling fix after the [1,000 increments](SERIES.md), not a new
scenario series. It does not change the launcher, proxy selection or
shortcut behavior. The portable archive differs only in its VERSION file.
