# Persist NO_PROXY source selection in a profile

$file = Join-Path $temp 'policy.json'
$startTool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$statusTool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Select-Rules([string]$Text) {
    [IO.File]::WriteAllText($file,$Text)
    Get-LauncherConfigCheck -Path $file -Required
}

Scenario 'Preserve the default for old profiles and built-in settings' {
    Equal (Read-LauncherConfig '').NoProxySource 'All'
    Equal (Select-Rules '{}').noProxySource 'All'
}

Scenario 'Normalize allowed source spelling to a predictable enumeration' {
    foreach ($mode in 'All','Process','Windows','None') {
        $r = Select-Rules ('{"noproxysource":"'+$mode.ToLowerInvariant()+'"}')
        Equal $r.noProxySource $mode
        Equal $r.suppliedFields @('NoProxySource')
        Equal $r.valid $true
    }
}

Scenario 'Reject empty, unknown and padded choices without echoing the supplied value' {
    foreach ($s in '', 'private-fixture', ' None ', 'Environment') {
        $r = Select-Rules ('{"NoProxySource":"'+$s+'"}')
        Equal $r.valid $false
        Equal $r.errorContext 'no_proxy_source'
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    }
}

Scenario 'Require a real JSON string rather than booleans, integers or null' {
    foreach ($v in 'false','0','null') {
        $r = Select-Rules ('{"NoProxySource":'+$v+'}')
        Equal $r.errorCode 'configuration_invalid'
        Equal $r.noProxySource $null
    }
}

Scenario 'Use profile inheritance in the offline preview without registry access' {
    function Get-ItemProperty { throw 'no live source' }
    $null = Select-Rules '{"NoProxySource":"Process"}'
    Equal (& $startTool -PlanOnly -ConfigPath $file -AsJson | ConvertFrom-Json).noProxySource 'Process'
}

Scenario 'Apply a canonical command-line override without changing the file' {
    $null = Select-Rules '{"NoProxySource":"Windows"}'
    $r = & $startTool -PlanOnly -ConfigPath $file -NoProxySource none -AsJson | ConvertFrom-Json
    Equal $r.noProxySource 'None'
    Equal (Read-LauncherConfig $file).NoProxySource 'Windows'
}

Scenario 'Apply an isolated profile to the runtime status summary' {
    $null = Select-Rules '{"NoProxySource":"None","AdditionalNoProxy":"office.test"}'
    $r = & $statusTool -ConfigPath $file -SkipAppCheck -Proxy invalid -AsJson | ConvertFrom-Json
    Equal $r.noProxySummary.source 'None'
    Equal $r.noProxyTokenCount 4
}

Scenario 'Prefer an explicitly supplied default over the file on status as well as startup' {
    $null = Select-Rules '{"NoProxySource":"None"}'
    $r = & $statusTool -ConfigPath $file -NoProxySource all -SkipAppCheck -Proxy invalid -Shareable | ConvertFrom-Json
    Equal $r.noProxySource 'All'
}

Scenario 'Do not hide an invalid profile by overriding the same field on the command line' {
    $null = Select-Rules '{"NoProxySource":"private-fixture"}'
    $r = & $statusTool -ConfigPath $file -NoProxySource None -SkipAppCheck -Shareable | ConvertFrom-Json
    Equal $r.configErrorContext 'no_proxy_source'
    Equal $r.selectionAttempts 0
}

Scenario 'Distinguish explicit inheritance changes in an offline comparison' {
    $null = Select-Rules '{"NoProxySource":"Windows"}'
    $r = Compare-LauncherConfigProfiles -ComparePath $file
    Equal $r.changedFields @('NoProxySource')
    Equal $r.onlySuppliedInComparison @('NoProxySource')
}
