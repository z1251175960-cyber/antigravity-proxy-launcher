# Persist discovery scope, scheduling budget and candidate cap

$p = Join-Path $temp 'discovery.json'
$launch = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$tool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Discovery-Profile([string]$Json) {
    [IO.File]::WriteAllText($p,$Json)
    Get-LauncherConfigCheck -Path $p -Required
}

Scenario 'Use identical default discovery policy for old and absent profiles' {
    foreach ($r in @((Discovery-Profile '{}'),(Get-LauncherConfigCheck))) {
        Equal $r.discoverySource 'All'
        Equal $r.discoveryMaxCandidates 256
        Equal $r.discoveryBudgetMilliseconds 0
    }
}

Scenario 'Accept exactly the discovery sources offered by the command line' {
    foreach ($s in 'All','Environment','Windows','Clash','Listeners') {
        $r = Discovery-Profile ('{"discoverySource":"'+$s.ToLowerInvariant()+'"}')
        Equal $r.discoverySource $s
        Equal $r.valid $true
    }
    Equal (Discovery-Profile '{"DiscoverySource":"Process"}').errorContext 'discovery_source'
}
