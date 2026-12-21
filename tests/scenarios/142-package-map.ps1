# Share explicit portable file mappings between packaging and verification

. (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
function Fake-Source([string]$Name,[int]$Size) {
    [IO.File]::WriteAllBytes((Join-Path $temp $Name), [byte[]]::new($Size))
}

Scenario 'Define the exact portable entry list independently from the current checkout' {
    Equal @((Get-LauncherPackageMap).psbase.Keys) @('LICENSE', 'README.md', 'VERSION', 'launcher.example.json', 'scripts/Get-AntigravityProxyStatus.ps1', 'scripts/Get-ShortcutMetadata.ps1', 'scripts/ProxyDiagnostics.ps1', 'scripts/ProxyLauncher.Common.ps1', 'scripts/Start-AntigravityWithCurrentProxy.ps1', 'scripts/diagnose.ps1', 'scripts/install-auto.ps1', 'scripts/uninstall-auto.ps1')
}

Scenario 'Resolve the quick-start guide as the portable readme' {
    $f = Get-LauncherPayloadFile $root README.md
    Equal $f.FullName (Join-Path $root 'docs\WINDOWS.md')
}

Scenario 'Verify all mapped runtime sources exist and fit the package size policy' {
    foreach ($entry in (Get-LauncherPackageMap).psbase.Keys) {
        $f = Get-LauncherPayloadFile $root $entry
        Check ($f -is [IO.FileInfo] -and $f.Length -gt 0 -and $f.Length -le 2MB)
    }
}

Scenario 'Do not expose user settings even when a local profile exists beside the package inputs' {
    Fake-Source launcher.local.json 3
    Reject { Get-LauncherPayloadFile $temp 'launcher.local.json' } 'Unknown portable'
    Reject { Get-LauncherPayloadFile $temp '../private-fixture' } 'Unknown portable'
}

Scenario 'Reject case-only entry aliases and noncanonical ZIP separators' {
    foreach ($entry in 'version','readme.md','scripts\diagnose.ps1','./LICENSE') {
        Reject { Get-LauncherPayloadFile $root $entry } 'Unknown portable'
    }
}

Scenario 'Reject missing runtime inputs by their logical portable name' {
    Reject { Get-LauncherPayloadFile $temp 'scripts/diagnose.ps1' } 'Missing portable source: scripts/diagnose.ps1'
}

Scenario 'Reject an empty package input before it can become a zero-byte ZIP entry' {
    Fake-Source LICENSE 0
    Reject { Get-LauncherPayloadFile $temp LICENSE } 'outside size limits'
}

Scenario 'Distinguish a directory named like a runtime file from a real file' {
    $null = [IO.Directory]::CreateDirectory((Join-Path $temp 'launcher.example.json'))
    Reject { Get-LauncherPayloadFile $temp launcher.example.json } 'regular package file'
}

Scenario 'Enforce the per-entry byte ceiling exactly' {
    Fake-Source VERSION 2097152
    Equal (Get-LauncherPayloadFile $temp VERSION).Length 2097152
    Fake-Source VERSION 2097153
    Reject { Get-LauncherPayloadFile $temp VERSION } 'size limits'
}

Scenario 'Keep one caller from leaking local map edits into a later package' {
    $m = Get-LauncherPackageMap
    $m['VERSION'] = 'private-fixture'
    Equal (Get-LauncherPackageMap)['VERSION'] 'VERSION'
    Equal (Get-LauncherPackageMap).Count 12
}
