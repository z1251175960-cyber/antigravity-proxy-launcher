# Fix the compatibility of bounded rejection totals and expose inventory coverage

$inventory = @(foreach ($p in 15001,15002,15003) { New-ProxyCandidate "localhost:$p" fixture })
function Get-LocalTcpListeners { @() }

Scenario 'Restore the bounded report contract and distinguish complete rejection from partial rejection' {
    $r = Get-ProxyDiscoveryReport -Candidates $inventory -MaxCandidates 1
    Equal $r.allCandidatesRejected $true
    Equal $r.allDiscoveredCandidatesRejected $false
    Equal $r.discoveredCandidateCount 3
    Equal $r.rejectedCount 1
}

Scenario 'Report full rejection only after visiting the whole inventory' {
    $r = Get-ProxyDiscoveryReport -Candidates $inventory
    Equal $r.allCandidatesRejected $true
    Equal $r.allDiscoveredCandidatesRejected $true
    Equal $r.unattemptedCount 0
}

Scenario 'Do not turn an empty inventory into a rejection' {
    $r = Get-ProxyDiscoveryReport -Candidates @()
    Equal $r.allCandidatesRejected $false
    Equal $r.allDiscoveredCandidatesRejected $false
    Equal $r.candidateCount 0
}

Scenario 'Expose whether enumeration and all permitted attempts completed' {
    Equal (Get-ProxyDiscoveryReport -Candidates $inventory).inventoryComplete $true
    Equal (Get-ProxyDiscoveryReport -Candidates $inventory -MaxCandidates 2).inventoryComplete $false
    Equal (Get-ProxyDiscoveryReport -Candidates @()).inventoryComplete $true
}

Scenario 'Separate provider failures from a successful empty query' {
    function Get-ProxyCandidates { throw 'private-fixture' }
    $r = Get-ProxyDiscoveryReport
    Equal $r.inventoryComplete $false
    Equal $r.sourceError 'Proxy discovery failed.'
    Equal $r.stopReason 'source_error'
    Equal (Get-ProxyDiscoveryReport -Candidates @()).stopReason 'complete'
}

Scenario 'Count already observed and newly checked endpoints independently' {
    $known = @{}
    $known[(Get-ProxyCandidateIdentity $inventory[0])] = Get-ProxyListenerValidation -Candidate $inventory[0]
    $r = Get-ProxyDiscoveryReport -Candidates $inventory -Observed $known
    Equal $r.reusedCount 1
    Equal $r.newValidationCount 2
    Equal ($r.reusedCount + $r.newValidationCount) $r.candidateCount
}

Scenario 'Attribute omitted endpoints to both the time and count constraints' {
    function Get-DiscoveryStepTimeout { 0 }
    $r = Get-ProxyDiscoveryReport -Candidates $inventory -MaxCandidates 2 -DiscoveryBudgetMilliseconds 200
    Equal $r.stopReason 'budget'
    Equal $r.skippedByLimit 1
    Equal $r.skippedByBudget 2
    Equal ($r.skippedByLimit + $r.skippedByBudget) $r.unattemptedCount
}

Scenario 'Summarize listener rejection reasons not covered by protocol status counts' {
    $r = Get-ProxyDiscoveryReport -Candidates $inventory
    Equal $r.validationReasonCounts.no_listener 3
    Equal @($r.protocolCodeCounts.PSObject.Properties).Count 0
}

Scenario 'Preserve coverage and attempted ordinals after JSON conversion' {
    $r = Get-ProxyDiscoveryReport -Candidates $inventory -MaxCandidates 1 | ConvertTo-Json -Depth 8 | ConvertFrom-Json
    Equal $r.stopReason 'candidate_limit'
    Equal $r.attempts[0].ordinal 1
    Equal $r.validationReasonCounts.no_listener 1
    Equal $r.skippedByBudget 0
}

Scenario 'Do not claim complete rejection when a reused candidate was accepted' {
    $v = Get-ProxyListenerValidation -Candidate $inventory[0]
    $v.Ok = $true
    $v.Reason = 'validated'
    $known = @{}
    $known[(Get-ProxyCandidateIdentity $inventory[0])] = $v
    $r = Get-ProxyDiscoveryReport -Candidates $inventory -Observed $known
    Equal $r.allCandidatesRejected $false
    Equal $r.allDiscoveredCandidatesRejected $false
    Equal $r.acceptedCount 1
    Equal $r.validationReasonCounts.validated 1
}
