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

Scenario 'Reject invalid candidate limits before considering a runtime proxy' {
    foreach ($v in '-1','0','1025','"10"','true','null') {
        $r = Discovery-Profile ('{"DiscoveryMaxCandidates":'+$v+'}')
        Equal $r.errorContext 'discovery_limit'
        Equal $r.valid $false
    }
}

Scenario 'Require an integer in the enabled budget range or an explicit zero' {
    foreach ($v in '-1','1','99','120001','"0"','true','null') {
        $r = Discovery-Profile ('{"DiscoveryBudgetMilliseconds":'+$v+'}')
        Equal $r.errorContext 'discovery_budget'
        Check ($r.hint -match '120000')
    }
}

Scenario 'Honor the smallest and largest allowed configuration values' {
    $small = Discovery-Profile '{"DiscoveryMaxCandidates":1,"DiscoveryBudgetMilliseconds":100}'
    $large = Discovery-Profile '{"DiscoveryMaxCandidates":1024,"DiscoveryBudgetMilliseconds":120000}'
    Equal $small.discoveryMaxCandidates 1
    Equal $small.discoveryBudgetMilliseconds 100
    Equal $large.discoveryMaxCandidates 1024
    Equal $large.discoveryBudgetMilliseconds 120000
}

Scenario 'Show the file discovery settings in a launch plan without opening a listener' {
    $null = Discovery-Profile '{"DiscoverySource":"Environment","DiscoveryMaxCandidates":8,"DiscoveryBudgetMilliseconds":400}'
    $r = & $launch -ConfigPath $p -PlanOnly -AsJson | ConvertFrom-Json
    Equal $r.discoverySource 'Environment'
    Equal $r.discoveryMaxCandidates 8
    Equal $r.discoveryBudgetMilliseconds 400
}

Scenario 'Allow command-line zero and default values to override profile limits' {
    $null = Discovery-Profile '{"DiscoverySource":"Windows","DiscoveryMaxCandidates":4,"DiscoveryBudgetMilliseconds":1000}'
    $r = & $launch -ConfigPath $p -DiscoveryBudgetMilliseconds 0 -DiscoveryMaxCandidates 256 -DiscoverySource all -PlanOnly -AsJson | ConvertFrom-Json
    Equal $r.discoverySource 'All'
    Equal $r.discoveryMaxCandidates 256
    Equal $r.discoveryBudgetMilliseconds 0
}

Scenario 'Keep launch and status overrides independent between successive invocations' {
    $null = Discovery-Profile '{"DiscoverySource":"Clash","DiscoveryMaxCandidates":6,"DiscoveryBudgetMilliseconds":900}'
    $r = & $tool -ConfigPath $p -Proxy invalid -SkipAppCheck -DiscoveryMaxCandidates 11 -AsJson | ConvertFrom-Json
    Equal $r.discoverySource 'Clash'
    Equal $r.discoveryMaxCandidates 11
    Equal $r.discoveryBudgetMilliseconds 900
    Equal (Read-LauncherConfig $p).DiscoveryMaxCandidates 6
}

Scenario 'Reject a malformed policy before contacting even an explicit loopback proxy' {
    $null = Discovery-Profile '{"DiscoveryBudgetMilliseconds":15}'
    $server = Start-LoopbackFixture
    try {
        $r = & $tool -ConfigPath $p -Proxy $server.Candidate.Uri.AbsoluteUri -AllowRemoteProxy -SkipAppCheck -AsJson | ConvertFrom-Json
        Equal $r.configErrorContext 'discovery_budget'
        Equal $server.Requests.Count 0
    } finally { Stop-LoopbackFixture $server }
}

Scenario 'Compare discovery policy in canonical order even when input properties are reversed' {
    $null = Discovery-Profile '{"DiscoveryBudgetMilliseconds":900,"DiscoveryMaxCandidates":5,"DiscoverySource":"listeners"}'
    $r = Compare-LauncherConfigProfiles -ComparePath $p
    Equal $r.changedFields @('DiscoverySource','DiscoveryMaxCandidates','DiscoveryBudgetMilliseconds')
}
