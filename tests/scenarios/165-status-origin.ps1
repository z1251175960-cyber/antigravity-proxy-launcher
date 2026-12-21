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

Scenario 'Keep hidden profiles loaded even without a successful Resolve-Path call' {
    $p = Config-File '{"UseChromiumProxy":false}'
    [IO.File]::SetAttributes($p,'Hidden')
    function Resolve-Path { throw 'must not re-resolve the file' }
    $r = Inspect-Origin $p
    Equal $r.configPathResolved $p
    Equal $r.configSource 'file'
    Equal $r.configLoaded $true
    Equal $r.useChromiumProxy $false
}

Scenario 'Do not erase evidence of an earlier load if a profile is renamed during status collection' {
    $p = Config-File '{"ProxyTimeoutMilliseconds":910}'
    function Get-ItemProperty {
        if ([IO.File]::Exists($p)) { [IO.File]::Move($p,($p+'.moved')) }
        [pscustomobject]@{}
    }
    $r = Inspect-Origin $p @{NoProxySource='Windows'}
    Check ([IO.File]::Exists($p+'.moved'))
    Equal $r.configSource 'file'
    Equal $r.configLoaded $true
    Equal $r.proxyTimeoutMilliseconds 910
}

Scenario 'Distinguish explicitly disabled configuration from a missing file' {
    $p = Config-File '{'
    $r = Inspect-Origin $p @{NoConfig=$true}
    Equal $r.configSource 'disabled'
    Equal $r.configPath $null
    Equal $r.configPathResolved $null
    Equal $r.configLoaded $false
    Equal $r.configError $null
}

Scenario 'Preserve a failed read as unavailable rather than reporting the fallback as the source' {
    $r = Inspect-Origin (Config-File '{"private-fixture":true}')
    Equal $r.configSource 'unavailable'
    Equal $r.configLoaded $false
    Equal $r.configSuppliedFields @()
    Equal $r.configErrorContext 'unknown_field'
    Equal $r.selectionAttempts 0
}

Scenario 'Return only explicitly set profile fields in canonical order' {
    $r = Inspect-Origin (Config-File '{"DiscoverySource":"Clash","Proxy":"Auto","SkipWindowCheck":true}')
    Equal $r.configSuppliedFields @('Proxy','DiscoverySource','SkipWindowCheck')
    Equal $r.configOverriddenFields @('Proxy')
}

Scenario 'Count explicitly bound false and zero as real overrides' {
    $p = Config-File '{"DiscoveryBudgetMilliseconds":500,"RequireOwnerPath":true}'
    $r = Inspect-Origin $p @{DiscoveryBudgetMilliseconds=0;RequireOwnerPath=$false}
    Equal $r.configOverriddenFields @('DiscoveryBudgetMilliseconds','RequireOwnerPath')
    Equal $r.discoveryBudgetMilliseconds 0
    Equal $r.requireOwnerPath $false
}

Scenario 'Do not report an override for an option absent from the file' {
    $r = Inspect-Origin (Config-File '{}') @{NoProxySource='None';DiscoverySource='Listeners'}
    Equal $r.configSuppliedFields @()
    Equal $r.configOverriddenFields @()
    Check ($r.healthCriteria -contains 'configuration')
}

Scenario 'Leave origin paths and profile field inventories out of support output' {
    $p = Config-File '{"ArgumentList":["private-fixture"]}'
    $raw = & $statusTool -Shareable -SkipAppCheck -Proxy invalid -ConfigPath $p
    Check ($raw -notmatch 'private-fixture|configSuppliedFields|configOverriddenFields|configPath')
    Equal ($raw | ConvertFrom-Json).configurationValid $true
}

Scenario 'Report a missing required file separately and never synthesize a loaded profile' {
    $r = Inspect-Origin (Join-Path $temp 'not-here.json')
    Equal $r.configSource 'unavailable'
    Equal $r.configErrorContext 'missing_configuration'
    Equal $r.configPathResolved $null
    Equal $r.configOverriddenFields @()
}
