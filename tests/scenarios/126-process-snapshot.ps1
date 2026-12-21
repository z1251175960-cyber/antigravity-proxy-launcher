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
