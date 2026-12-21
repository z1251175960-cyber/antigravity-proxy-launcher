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

Scenario 'Ignore invalid system IDs before issuing process queries' {
    function Get-Process { throw 'should not run' }
    foreach ($id in 0,-1) { Equal (Get-ProxyOwnerEvidence $id).Reason 'process_not_found' }
}

Scenario 'Distinguish a process that disappeared from an ambiguous result set' {
    Equal (Evidence @()).Reason 'process_not_found'
    Equal (Evidence @((Record),(Record))).Reason 'process_ambiguous'
}

Scenario 'Refuse a process record belonging to a different PID' {
    $x = Record
    $x.Id = 31
    $e = Evidence $x
    Equal $e.Reason 'process_id_mismatch'
    Equal $e.Recognized $false
}

Scenario 'Treat missing or malformed process names as unavailable' {
    Equal (Evidence ([pscustomobject]@{Id=30})).Reason 'process_query_failed'
    Equal (Evidence (Record -Name '')).Recognized $false
}

Scenario 'Reject a namesake library or script masquerading as an executable basename' {
    foreach ($ext in '.cmd','.dll','.exe.bak','') {
        $e = Evidence (Record -Path ('C:\Tools\mihomo'+$ext))
        Equal $e.Reason 'executable_name_mismatch'
        Equal $e.PathMatched $false
    }
}

Scenario 'Reject relative, control-bearing and non-text process path observations' {
    foreach ($s in 'mihomo.exe','C:relative\mihomo.exe',"C:\bad`n\mihomo.exe",42) {
        Equal (Evidence (Record -Path $s)).Recognized $false
    }
}

Scenario 'Keep unreadable executable paths distinguishable from confirmed matches' {
    $p = Evidence ([pscustomobject]@{ProcessName='mihomo';Id=30})
    Equal $p.NameMatched $true
    Equal $p.PathMatched $false
    Equal $p.Reason 'name_allowed_path_unavailable'
}

Scenario 'Verify matching absolute executable paths with spaces and Windows casing' {
    $e = Evidence (Record -Name 'Mihomo' -Path 'D:\Local Apps\MIHOMO.EXE')
    Check ($e.Recognized -and $e.PathMatched -and $e.NameMatched)
    Equal $e.ExecutablePath 'D:\Local Apps\MIHOMO.EXE'
    Equal $e.Reason 'name_and_path_match'
}

Scenario 'Omit unrelated program paths from rejected process evidence' {
    $e = Evidence (Record -Name 'editor' -Path 'C:\private-fixture\editor.exe')
    Equal $e.Reason 'process_name_not_allowed'
    Equal $e.ExecutablePath $null
    Equal (Evidence (Record -Name 'mihomo-windows/extra' -Path $null)).Recognized $false
}
