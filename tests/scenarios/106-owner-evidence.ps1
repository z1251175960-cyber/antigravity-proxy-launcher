# Fix process lookup failures obscuring later candidates

function Evidence($Record) {
    function Get-Process { $Record }
    Get-ProxyOwnerEvidence -ProcessId 30
}
function Record([string]$Name='mihomo',$Path='C:\Tools\mihomo.exe') {
    [pscustomobject]@{Id=30;ProcessName=$Name;Path=$Path}
}

Scenario 'Convert a failed process query to negative evidence rather than aborting discovery' {
    function Get-Process { throw 'private-fixture' }
    $p = Get-ProxyOwnerEvidence -ProcessId 30
    Equal $p.Recognized $false
    Equal $p.Reason 'process_query_failed'
    Check (($p | ConvertTo-Json) -notmatch 'private-fixture')
}
