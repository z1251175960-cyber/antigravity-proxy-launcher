# Share a scheduling deadline between Auto selection and its optional report

function Timed-Selection([int[]]$Steps,[int]$Success=0,[int]$Max=3,[switch]$Report,[switch]$Direct) {
    $queue = [Collections.Generic.Queue[int]]::new()
    foreach ($s in $Steps) { $queue.Enqueue($s) }
    $costs = [Collections.Generic.List[int]]::new()
    $clocks = [Collections.Generic.List[object]]::new()
    function Get-DiscoveryStepTimeout($Clock,$Budget,$PerProbe) {
        $clocks.Add($Clock)
        if ($Budget -ne 600 -or $PerProbe -ne 450) { throw 'Wrong limits.' }
        $queue.Dequeue()
    }
    function Get-ProxyCandidates {
        foreach ($i in 1..3) { New-ProxyCandidate ('localhost:'+(12000+$i)) fixture }
    }
    function Get-ProxyListenerValidation($Candidate,$TimeoutMilliseconds) {
        $costs.Add($TimeoutMilliseconds)
        $ok = $Candidate.Port -eq $Success
        [pscustomobject]@{
            Ok=$ok; Protocol='http'; TransportScheme='http'; ProtocolCode='ok'
            ProtocolStatusCode=200; Reason='fixture'; Detail='fixture'
            OwnerProcessId=10; OwnerProcessName='mihomo'; OwnerPathVerified=$true; ListenerCount=1
        }
    }
    $proxyArg = if ($Direct) { 'localhost:12001' } else { 'Auto' }
    $r = Resolve-LocalProxy -Proxy $proxyArg -DiscoveryBudgetMilliseconds 600 -TimeoutMilliseconds 450 -DiscoveryMaxCandidates $Max -IncludeDiscoveryReport:$Report -AsResult
    [pscustomobject]@{Result=$r; Costs=$costs.ToArray(); Clocks=$clocks.ToArray(); Report=$r.DiscoveryReport}
}

Scenario 'Do not start a candidate after inventory consumes the entire scheduling allowance' {
    $s = Timed-Selection @(0)
    Equal $s.Costs @()
    Equal $s.Result.BudgetExhausted $true
    Equal $s.Result.SelectionAttempts 0
    Equal (Get-LauncherErrorCode $s.Result.Error) 'discovery_budget_exhausted'
}

Scenario 'Shorten a later selection attempt instead of resetting the entire timeout' {
    $s = Timed-Selection @(450,110,0)
    Equal $s.Costs @(450,110)
    Equal $s.Result.SelectionAttempts 2
    Equal $s.Result.CandidateLimitReached $false
}

Scenario 'Keep a successful selection if the optional report runs out of time' {
    $s = Timed-Selection @(450,0) -Success 12001 -Report
    Equal $s.Result.Candidate.Port 12001
    Equal $s.Result.BudgetExhausted $false
    Equal $s.Report.budgetExhausted $true
    Equal $s.Report.unattemptedCount 2
    Equal $s.Result.Error $null
}

Scenario 'Pass one monotonic clock through selection and report generation' {
    $s = Timed-Selection @(450,300,100) -Success 12002 -Report
    Equal $s.Clocks.Count 3
    Check ([object]::ReferenceEquals($s.Clocks[0],$s.Clocks[2]))
    Equal $s.Costs @(450,300,100)
    Equal @($s.Report.attempts.reusedValidation) @($true,$true,$false)
}

Scenario 'Prefer the candidate limit if no further attempt was permitted anyway' {
    $s = Timed-Selection @(450) -Max 1 -Report
    Equal $s.Result.CandidateLimitReached $true
    Equal $s.Result.BudgetExhausted $false
    Equal $s.Clocks.Count 1
}

Scenario 'Retain the explicit proxy timeout when automatic discovery is not requested' {
    $s = Timed-Selection @() -Direct -Success 12001
    Equal $s.Clocks.Count 0
    Equal $s.Costs @(450)
    Equal $s.Result.Candidate.Port 12001
}

Scenario 'Start a separate discovery budget after validating an explicit endpoint' {
    $s = Timed-Selection @(300,0) -Direct -Success 12001 -Report
    Equal $s.Costs @(450,300)
    Equal $s.Report.attempts[0].reusedValidation $true
    Equal $s.Report.budgetExhausted $true
}

Scenario 'Avoid mislabeling a completed unsuccessful scan as a scheduling timeout' {
    $s = Timed-Selection @(450,200,100)
    Equal (Get-LauncherErrorCode $s.Result.Error) 'proxy_not_found'
    Equal $s.Result.BudgetExhausted $false
}

Scenario 'Make budgeting available consistently to both command-line tools' {
    foreach ($name in 'Start-AntigravityWithCurrentProxy.ps1','Get-AntigravityProxyStatus.ps1') {
        $cmd = Join-Path $root "scripts\$name"
        Reject { & $cmd -DiscoveryBudgetMilliseconds 50 } 'DiscoveryBudgetMilliseconds'
    }
    Reject { & $cmd -ConfigOnly -DiscoveryBudgetMilliseconds 500 } 'without -DiscoveryBudgetMilliseconds'
}

Scenario 'Expose the requested budget and no false timeout before a probe can start' {
    $cmd = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $r = & $cmd -NoConfig -SkipAppCheck -DiscoveryBudgetMilliseconds 2500 -Proxy 'invalid' -AsJson | ConvertFrom-Json
    Equal $r.discoveryBudgetMilliseconds 2500
    Equal $r.discoveryBudgetExhausted $false
    Equal $r.selectionAttempts 0
}
