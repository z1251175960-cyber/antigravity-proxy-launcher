# Limit the time spent scheduling discovery report probes

function Window([long]$Elapsed,[int]$Cap=500,[int]$Each=300) {
    Get-DiscoveryStepTimeout ([pscustomobject]@{ElapsedMilliseconds=$Elapsed}) $Cap $Each
}
function Report-Slice([int[]]$Permits,[int]$Total=3,[int]$Limit=10,[int]$Reused=0) {
    $queue = [Collections.Generic.Queue[int]]::new()
    foreach ($size in $Permits) { $queue.Enqueue($size) }
    $timeouts = [Collections.Generic.List[int]]::new()
    $saved = @{}
    $items = @(foreach ($i in 1..$Total) { New-ProxyCandidate ('localhost:'+(11000+$i)) fixture })
    function Get-LocalTcpListeners { @() }
    for ($i=0;$i -lt $Reused;$i++) {
        $saved[(Get-ProxyCandidateIdentity $items[$i])] = Get-ProxyListenerValidation -Candidate $items[$i]
    }
    $check = (Get-Command Get-ProxyListenerValidation).ScriptBlock
    function Get-DiscoveryStepTimeout { $queue.Dequeue() }
    # Capture the actual timeout passed into listener validation.
    $r = & {
        function Get-ProxyListenerValidation($Candidate,$TimeoutMilliseconds,$ConnectTarget,[switch]$AllowUnknownOwner) {
            $timeouts.Add($TimeoutMilliseconds)
            & $check -Candidate $Candidate -TimeoutMilliseconds $TimeoutMilliseconds -ConnectTarget $ConnectTarget
        }
        Get-ProxyDiscoveryReport -Candidates $items -MaxCandidates $Limit -DiscoveryBudgetMilliseconds 750 -Observed $saved
    }
    [pscustomobject]@{Summary=$r;Timeouts=$timeouts.ToArray()}
}

Scenario 'Cap each report step by both the remaining time and the per-probe timeout' {
    Equal (Window 0) 300
    Equal (Window 320) 180
    Equal (Window 498) 0
}

Scenario 'Leave a zero total budget disabled even after a long enumeration' {
    Equal (Window 9999999 0 1500) 1500
    Equal (Window 9999999 60000 1000) 0
}

Scenario 'Use the exact minimum probe size instead of rounding up a shorter interval' {
    Equal (Window 400) 100
    Equal (Window 401) 0
    Equal (Window 500) 0
}

Scenario 'Stop before the first listener lookup after budget exhaustion' {
    $r = Report-Slice @(0)
    Equal $r.Timeouts @()
    Equal $r.Summary.budgetExhausted $true
    Equal $r.Summary.attempts @()
    Equal $r.Summary.allCandidatesRejected $false
}

Scenario 'Keep attempts and rejected totals distinct from omitted candidates' {
    $r = (Report-Slice @(200,0)).Summary
    Equal $r.candidateCount 1
    Equal $r.rejectedCount 1
    Equal $r.unattemptedCount 2
    Equal $r.discoveredCandidateCount 3
    Equal $r.allCandidatesRejected $true
    Equal $r.allDiscoveredCandidatesRejected $false
}

Scenario 'Record the actual per-attempt allowance in the report' {
    $r = Report-Slice @(350,170,100)
    Equal $r.Timeouts @(350,170,100)
    Equal @($r.Summary.attempts.timeoutMilliseconds) @(350,170,100)
    Equal $r.Summary.budgetExhausted $false
    Equal $r.Summary.allCandidatesRejected $true
}

Scenario 'Reuse a previous observation even after time runs out for new work' {
    $r = Report-Slice @(0) -Reused 1
    Equal $r.Timeouts @()
    Equal $r.Summary.attempts[0].reusedValidation $true
    Equal $r.Summary.attempts[0].timeoutMilliseconds $null
    Equal $r.Summary.unattemptedCount 2
}

Scenario 'Distinguish a count cap from a time cutoff in report metadata' {
    $r = (Report-Slice @(200) -Limit 1).Summary
    Equal $r.candidatesTruncated $true
    Equal $r.budgetExhausted $false
    Equal $r.unattemptedCount 2
    Equal $r.allCandidatesRejected $true
    Equal $r.allDiscoveredCandidatesRejected $false
}

Scenario 'Keep ordinals contiguous when only a subset has prior evidence' {
    $r = Report-Slice @(170,0) -Reused 1
    Equal @($r.Summary.attempts.ordinal) @(1,2)
    Equal $r.Timeouts @(170)
    Equal $r.Summary.discoveryBudgetMilliseconds 750
}

Scenario 'Reject unsupported scheduling intervals without starting discovery' {
    foreach ($v in -1,1,99,120001) { Reject { Get-ProxyDiscoveryReport -Candidates @() -DiscoveryBudgetMilliseconds $v } 'DiscoveryBudgetMilliseconds' }
    foreach ($v in 0,100,120000) { Equal (Get-ProxyDiscoveryReport -Candidates @() -DiscoveryBudgetMilliseconds $v).candidateCount 0 }
}
