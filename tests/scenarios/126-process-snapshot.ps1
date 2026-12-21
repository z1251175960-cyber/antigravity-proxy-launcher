# Fix CIM process lookup failures hiding network diagnostics

function Proc([int]$Number,[string]$Name='Antigravity.exe',$Parent=10) {
    [pscustomobject]@{Name=$Name;ProcessId=$Number;ParentProcessId=$Parent;CommandLine='private-fixture'}
}

Scenario 'Preserve a usable unavailable result when CIM is disabled' {
    function Get-CimInstance { throw 'private-fixture' }
    $s = Get-DiagnosticProcessSnapshot
    Equal $s.state 'unavailable'
    Equal $s.rows @()
    Check (($s | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Return an explicit skip state without ever contacting CIM' {
    function Get-CimInstance { throw 'CIM should not run' }
    $s = Get-DiagnosticProcessSnapshot -Skip
    Equal $s.state 'skipped'
    Equal $s.truncated $false
}

Scenario 'Keep a successful empty inventory distinct from access denied' {
    function Get-CimInstance { @() }
    $s = Get-DiagnosticProcessSnapshot
    Equal $s.state 'complete'
    Equal $s.rows @()
}
