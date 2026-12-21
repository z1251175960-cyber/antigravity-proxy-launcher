# Fix profile origin reporting when files change during validation

$statusTool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Config-File([string]$Value='{}') {
    $file = Join-Path $temp ('private-fixture ['+[guid]::NewGuid().ToString('N')+'].json')
    [IO.File]::WriteAllText($file,$Value)
    return $file
}
function Inspect-Origin([string]$File,[hashtable]$Overrides=@{}) {
    & $statusTool -ConfigPath $File -Proxy invalid -SkipAppCheck -AsJson @Overrides | ConvertFrom-Json
}

Scenario 'Take the resolved source path from the same snapshot as loaded settings' {
    $p = Config-File
    $s = Read-LauncherConfig $p -Required -AsSnapshot
    Equal $s.sourcePath $p
    Equal (Read-LauncherConfig '' -AsSnapshot).sourcePath $null
    Check (-not (Read-LauncherConfig $p).PSObject.Properties['sourcePath'])
}
