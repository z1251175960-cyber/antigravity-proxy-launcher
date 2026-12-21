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
