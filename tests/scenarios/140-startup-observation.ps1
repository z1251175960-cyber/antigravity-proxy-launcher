# Use the launched process handle and a monotonic startup deadline

function Fake-Process([int]$VisibleOn=1,[int]$ExitOn=0) {
    $p = [pscustomobject]@{
        Id=199; HasExited=$false; ExitCode=4; MainWindowHandle=[IntPtr]::Zero
        Seen=0; VisibleOn=$VisibleOn; ExitOn=$ExitOn
    }
    $p | Add-Member ScriptMethod Refresh {
        $this.Seen++
        if ($this.Seen -eq $this.VisibleOn) { $this.MainWindowHandle = [IntPtr]::new(1) }
        if ($this.Seen -eq $this.ExitOn) { $this.HasExited = $true }
    }
    $p
}

Scenario 'Observe the original process without reacquiring it by name or PID' {
    function Get-Process { throw 'unexpected lookup' }
    $r = Wait-AntigravityStartup (Fake-Process)
    Equal $r.processId 199
    Equal $r.windowCheck 'visible'
    Equal $r.observations 1
}

Scenario 'Distinguish an explicit no-window launch from a visible application' {
    $r = Wait-AntigravityStartup (Fake-Process 0) -SkipWindowCheck
    Equal $r.windowCheck 'skipped'
    Equal $r.observations 1
    Check ($r.elapsedMilliseconds -ge 0)
}

Scenario 'Do not access the native window handle when the check is disabled' {
    $p = Fake-Process 0
    $p.PSObject.Properties.Remove('MainWindowHandle')
    Equal (Wait-AntigravityStartup $p -SkipWindowCheck).windowCheck 'skipped'
}

Scenario 'Never treat an early exit as success even when a window check was skipped' {
    Reject { Wait-AntigravityStartup (Fake-Process 0 1) -SkipWindowCheck } 'exited.*PID 199, code 4'
}

Scenario 'Prioritize an observed exit over a stale window handle' {
    Reject { Wait-AntigravityStartup (Fake-Process 1 1) } 'exited during startup'
}

Scenario 'Wait for a later window observation without busy polling' {
    $delays = [Collections.Generic.List[int]]::new()
    function Start-Sleep([int]$Milliseconds) { $delays.Add($Milliseconds) }
    $r = Wait-AntigravityStartup (Fake-Process 3)
    Equal $r.observations 3
    Equal $delays.ToArray() @(250,250)
}

Scenario 'Stop observing a child that exits during a later refresh' {
    function Start-Sleep {}
    $p = Fake-Process 9 2
    Reject { Wait-AntigravityStartup $p } 'exited'
    Equal $p.Seen 2
}

Scenario 'Categorize inaccessible process properties without displaying native errors' {
    $p = Fake-Process
    $p | Add-Member ScriptMethod Refresh { throw 'private-fixture' } -Force
    Reject { Wait-AntigravityStartup $p } 'startup observation failed'
    Equal (Get-LauncherErrorCode 'Antigravity startup observation failed.') 'app_observation_failed'
}

Scenario 'Validate the observation interval before any process operation' {
    $p = Fake-Process
    foreach ($limit in 0,301) { Reject { Wait-AntigravityStartup $p $limit } 'TimeoutSeconds' }
    Equal $p.Seen 0
}

Scenario 'Check a real one-second wait against the monotonic deadline' {
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $p = Fake-Process 0
    Reject { Wait-AntigravityStartup $p -TimeoutSeconds 1 } 'visible window within 1 seconds'
    Check ($watch.ElapsedMilliseconds -ge 950 -and $watch.ElapsedMilliseconds -lt 5000)
    Check (-not $p.HasExited)
}
