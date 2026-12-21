# Fix discovery limits applying to reports but not automatic selection

function Select-TestProxy([int]$Limit=2,[int]$Good=0,[int]$Total=3,[switch]$Report,[string]$Proxy='Auto') {
    $probes = [Collections.Generic.List[int]]::new()
    function Get-ProxyCandidates {
        for ($i=1;$i -le $Total;$i++) { New-ProxyCandidate ('localhost:'+(14000+$i)) test }
    }
    function Get-LocalTcpListeners([int]$LocalPort) {
        $probes.Add($LocalPort)
        if ($LocalPort -eq $Good) { [pscustomobject]@{LocalAddress='127.0.0.1';LocalPort=$LocalPort;OwningProcess=34} }
    }
    function Get-ProxyOwnerEvidence { [pscustomobject]@{Recognized=$true;ProcessName='mihomo';PathMatched=$true;ExecutablePath=$null;Reason='name_and_path_match'} }
    function Test-ProxyProtocol { [pscustomobject]@{Ok=$true;Detail='accepted';Code='ok';StatusCode=200;Protocol='http';TransportScheme='http'} }
    $r = Resolve-LocalProxy -Proxy $Proxy -DiscoveryMaxCandidates $Limit -IncludeDiscoveryReport:$Report -AsResult
    [pscustomobject]@{Result=$r;Ports=$probes.ToArray();Report=$r.DiscoveryReport}
}

Scenario 'Stop before a working candidate outside the configured prefix' {
    $s = Select-TestProxy -Limit 1 -Good 14002
    Equal $s.Ports @(14001)
    Equal $s.Result.Candidate $null
    Equal $s.Result.CandidateLimitReached $true
}

Scenario 'Allow a match on the last available candidate within the bound' {
    $s = Select-TestProxy -Limit 2 -Good 14002
    Equal $s.Result.Candidate.Port 14002
    Equal $s.Result.SelectionAttempts 2
    Equal $s.Result.CandidateLimitReached $false
}

Scenario 'Report no truncation for an exhausted set exactly equal to the bound' {
    $s = Select-TestProxy -Total 2 -Limit 2 -Report
    Equal $s.Result.CandidateLimitReached $false
    Equal $s.Report.candidatesTruncated $false
    Equal $s.Report.rejectedCount 2
}

Scenario 'Count zero attempts when no provider supplied a candidate' {
    $s = Select-TestProxy -Total 0 -Report
    Equal $s.Result.SelectionAttempts 0
    Equal $s.Report.candidateCount 0
    Equal $s.Report.attempts @()
    Equal $s.Result.CandidateLimitReached $false
}

Scenario 'Preserve the total discovered count when selection stops at the cap' {
    $s = Select-TestProxy -Total 6 -Limit 2 -Report
    Equal $s.Report.discoveredCandidateCount 6
    Equal $s.Report.candidateCount 2
    Equal $s.Report.candidatesTruncated $true
    Equal $s.Ports @(14001,14002)
}

Scenario 'Reuse an early success and visit the rest of a requested report only once' {
    $s = Select-TestProxy -Good 14001 -Limit 2 -Report
    Equal $s.Result.SelectionAttempts 1
    Equal $s.Ports @(14001,14002)
    Equal @($s.Report.attempts.reusedValidation) @($true,$false)
}

Scenario 'Do not enumerate the rest of an allowed prefix after a success without a report' {
    $s = Select-TestProxy -Good 14001 -Limit 10
    Equal $s.Report $null
    Equal $s.Ports @(14001)
}

Scenario 'Exclude explicit endpoint validation from automatic selection counters' {
    $s = Select-TestProxy -Proxy 'localhost:14003' -Limit 1 -Good 14003
    Equal $s.Result.Candidate.Port 14003
    Equal $s.Result.SelectionAttempts 0
    Equal $s.Ports @(14003)
}

Scenario 'Expose an actionable reason for a truncated unsuccessful search' {
    $s = Select-TestProxy -Limit 1 -Total 3
    Equal (Get-LauncherErrorCode $s.Result.Error) 'discovery_limit_reached'
    Check ($s.Result.Error -match 'DiscoveryMaxCandidates')
    Equal (Get-LauncherErrorCode (Select-TestProxy -Limit 4).Result.Error) 'proxy_not_found'
}

Scenario 'Give launcher and status the same validated discovery cap and report selection counts' {
    foreach ($file in 'Start-AntigravityWithCurrentProxy.ps1','Get-AntigravityProxyStatus.ps1') {
        $cmd = Join-Path $root "scripts\$file"
        Reject { & $cmd -DiscoveryMaxCandidates 0 } 'DiscoveryMaxCandidates'
        Reject { & $cmd -DiscoveryMaxCandidates 1025 } 'DiscoveryMaxCandidates'
    }
    $s = & $cmd -Proxy 'invalid' -NoConfig -SkipAppCheck -AsJson | ConvertFrom-Json
    Equal $s.selectionAttempts 0
    Equal $s.candidateLimitReached $false
}
