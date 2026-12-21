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
