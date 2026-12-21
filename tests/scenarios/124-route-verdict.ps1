# Fix skipped diagnostic routes being counted as failed network requests

function Fake-Transfer([string]$Label,[string]$State) {
    switch ($State) {
        'reachable' { New-DiagnosticEndpointResult $Label '403' 0 }
        'failed' { New-DiagnosticEndpointResult $Label '000' 28 }
        'skipped' { New-SkippedDiagnosticRoute $Label not_requested }
    }
}
function Compare-Routes($Direct,$Proxy,$Expected) {
    $a = Fake-Transfer direct $Direct
    $b = Fake-Transfer proxy $Proxy
    Equal (Get-DiagnosticVerdict $a $b) $Expected
    Equal $a.state $Direct
    Equal $b.state $Proxy
    Equal $a.attempted ($Direct -ne 'skipped')
    Equal $b.attempted ($Proxy -ne 'skipped')
}

Scenario 'Represent a missing verified proxy as skipped rather than failed' {
    $row = New-SkippedDiagnosticRoute proxy proxy_unavailable
    Equal $row.attempted $false
    Equal $row.state 'skipped'
    Equal $row.curlExitCode $null
    Equal $row.ok $false
    Equal $row.code 'proxy_unavailable'
}

Scenario 'Do not blame an unavailable proxy for a failed direct request' {
    Compare-Routes failed skipped direct_only_failed
}

Scenario 'Recognize direct reachability even when a proxy was not attempted' {
    Compare-Routes reachable skipped direct_only_reachable
}

Scenario 'Keep an all-skipped comparison distinct from two failed transfers' {
    Compare-Routes skipped skipped no_route_attempted
}

Scenario 'Handle a failed proxied transfer without assuming a direct request' {
    Compare-Routes skipped failed proxy_only_failed
}

Scenario 'Recognize a reachable proxied route when direct testing is disabled' {
    Compare-Routes skipped reachable proxy_only_reachable
}

Scenario 'Call both routes failed only when both were actually attempted' {
    Compare-Routes failed failed both_failed
}

Scenario 'Avoid diagnosing a policy block from a failed direct exchange alone' {
    Compare-Routes failed reachable direct_failed_proxy_reachable
}

Scenario 'Keep an explicit proxy failure visible when the direct path works' {
    Compare-Routes reachable failed direct_reachable_proxy_failed
}

Scenario 'Report both routes reachable even when the server returns HTTP errors' {
    Compare-Routes reachable reachable both_reachable
}
