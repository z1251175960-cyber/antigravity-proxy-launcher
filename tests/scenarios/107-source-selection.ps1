# Let users select a single source for automatic discovery

$realListeners = (Get-Command Get-ActiveProxyCandidates).ScriptBlock
$realEnv = (Get-Command Get-EnvironmentProxyCandidates).ScriptBlock
$seen = [Collections.Generic.List[string]]::new()
function Get-EnvironmentProxyCandidates { $seen.Add('Environment'); New-ProxyCandidate 'localhost:7111' env }
function Get-WindowsProxyCandidates { $seen.Add('Windows'); New-ProxyCandidate 'localhost:7222' windows }
function Get-ClashProxyCandidates { $seen.Add('Clash'); New-ProxyCandidate 'localhost:7333' yaml }
function Get-ActiveProxyCandidates { $seen.Add('Listeners'); New-ProxyCandidate 'localhost:7444' listener }

Scenario 'Read only inherited proxy endpoints when the environment is selected' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Environment)
    Equal @($found.Port) @(7111)
    Equal $seen.ToArray() @('Environment')
}

Scenario 'Use registry discovery without inspecting application runtime files' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Windows)
    Equal @($found.Port) @(7222)
    Equal $seen.ToArray() @('Windows')
}

Scenario 'Select only supported Clash settings and skip listener enumeration' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Clash)
    Equal @($found.Port) @(7333)
    Equal $seen.ToArray() @('Clash')
}

Scenario 'Permit active listener discovery independently of saved settings' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Listeners)
    Equal @($found.Port) @(7444)
    Equal $seen.ToArray() @('Listeners')
}

Scenario 'Keep the default source order stable across all four providers' {
    $seen.Clear()
    $r = @(Get-ProxyCandidates)
    Equal @($r.Port) @(7111,7222,7333,7444)
    Equal $seen.ToArray() @('Environment','Windows','Clash','Listeners')
}

Scenario 'Reject unknown or empty source filters without querying providers' {
    $seen.Clear()
    Reject { Get-ProxyCandidates -DiscoverySource Other } 'DiscoverySource'
    Reject { Get-ProxyCandidates -DiscoverySource '' } 'DiscoverySource'
    Equal $seen.Count 0
}

Scenario 'Cache one process observation for multiple ports only within an active scan' {
    $seen.Clear()
    $calls = [Collections.Generic.List[int]]::new()
    function Get-LocalTcpListeners {
        foreach ($p in 7001,7002) { [pscustomobject]@{LocalAddress='127.0.0.1';LocalPort=$p;OwningProcess=20} }
    }
    function Get-ProxyOwnerEvidence([int]$ProcessId) {
        $calls.Add($ProcessId)
        [pscustomobject]@{ProcessName='mihomo';Recognized=$true}
    }
    foreach ($pass in 1..2) { Equal @(& $realListeners).Count 4; Equal $calls.Count $pass }
}

Scenario 'Do not invent multiple Windows source labels for one case-insensitive variable' {
    $seen.Clear()
    $prior = [Environment]::GetEnvironmentVariable('HTTP_PROXY','Process')
    try {
        $env:HTTP_PROXY = 'http://127.0.0.1:24157'
        $r = @(& $realEnv | Where-Object { $_.Source -ieq 'Environment: HTTP_PROXY' })
        Equal $r.Count 1
        Equal $r[0].Port 24157
    } finally { [Environment]::SetEnvironmentVariable('HTTP_PROXY',$prior,'Process') }
}

Scenario 'Share the requested source with automatic resolution and its discovery report' {
    $seen.Clear()
    function Get-LocalTcpListeners { @() }
    $r = Resolve-LocalProxy -DiscoverySource Windows -AsResult -IncludeDiscoveryReport
    Equal $r.DiscoveryReport.candidateCount 1
    Equal $r.DiscoveryReport.attempts[0].port 7222
    Equal $seen.ToArray() @('Windows')
}

Scenario 'Expose the same source switch on the start and status commands' {
    $seen.Clear()
    $s = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $a = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    $r = & $s -NoConfig -Proxy 'invalid' -DiscoverySource Clash -SkipAppCheck -AsJson | ConvertFrom-Json
    Equal $r.discoverySource 'Clash'
    Reject { & $s -NoConfig -ConfigOnly -DiscoverySource Windows } 'without -DiscoverySource'
    foreach ($cmd in $s,$a) { Reject { & $cmd -DiscoverySource None } 'DiscoverySource' }
}
