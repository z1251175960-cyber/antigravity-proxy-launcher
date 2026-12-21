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

Scenario 'Retain the child name and ID if the parent query fails' {
    function Get-CimInstance($Class,$Filter) { if ($Filter -like 'ProcessId=*') { throw 'private-fixture' }; Proc 42 }
    $r = Get-DiagnosticProcessSnapshot
    Equal $r.state 'partial'
    Equal $r.rows[0].parent '?'
    Equal $r.rows[0].pid 42
}

Scenario 'Query the same parent only once for several matching workers' {
    $calls = [Collections.Generic.List[string]]::new()
    function Get-CimInstance($Class,$Filter) {
        if ($Filter -like 'ProcessId=*') { $calls.Add($Filter); return [pscustomobject]@{Name='parent.exe'} }
        Proc 20; Proc 21 'language_server_x64.exe'
    }
    $s = Get-DiagnosticProcessSnapshot
    Equal $calls.ToArray() @('ProcessId=10')
    Equal @($s.rows.parent) @('parent.exe','parent.exe')
    Check (($s | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Do not query a non-numeric parent identifier' {
    function Get-CimInstance($Class,$Filter) { if ($Filter -like 'ProcessId=*') { throw 'invalid lookup' }; Proc 17 -Parent '1.1' }
    $r = Get-DiagnosticProcessSnapshot
    Equal $r.state 'complete'
    Equal $r.rows[0].parent '?'
}

Scenario 'Recheck the literal language server prefix and deduplicate process IDs' {
    function Get-CimInstance { Proc 20 'languageXserver.exe' 0; Proc 21 'language_server.exe' 0; Proc 21 -Parent 0; Proc 0 }
    $r = Get-DiagnosticProcessSnapshot
    Equal $r.rows.Count 1
    Equal $r.rows[0].name 'language_server.exe'
}

Scenario 'Set truncation only if another usable record was omitted' {
    function Get-CimInstance { Proc 12 -Parent 0; Proc 13 -Parent 0 }
    Equal (Get-DiagnosticProcessSnapshot -Limit 2).truncated $false
    $r = Get-DiagnosticProcessSnapshot -Limit 1
    Equal $r.truncated $true
    Equal $r.rows.Count 1
}

Scenario 'Exclude malformed process records while keeping later matches' {
    function Get-CimInstance { [pscustomobject]@{ProcessId=10}; Proc 12 -Parent 0 }
    $r = Get-DiagnosticProcessSnapshot
    Equal $r.state 'partial'
    Equal $r.rows[0].pid 12
}

Scenario 'Expose an opt-out switch and process collection state in diagnostic JSON' {
    function Get-CimInstance { throw 'private-fixture' }
    $cmd = Join-Path $root 'scripts\diagnose.ps1'
    $o = @{Route='Proxy';Proxy='invalid';EndpointUrl='https://localhost:1';AsJson=$true}
    $s = & $cmd @o -SkipProcessCheck | ConvertFrom-Json
    Equal $s.processState 'skipped'
    Equal $s.processes @()
    Equal (& $cmd @o | ConvertFrom-Json).processState 'unavailable'
}
