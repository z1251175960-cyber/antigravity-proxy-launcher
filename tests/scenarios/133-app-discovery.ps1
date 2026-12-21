# Fix missing installation roots and validate registered application paths

function Roots([string]$Local='', [string]$Program='', [string]$X86='') {
    Get-AntigravityInstallCandidates -LocalRoot $Local -ProgramRoot $Program -ProgramRootX86 $X86 -SkipRegistry
}
function Registry-Values($Values) {
    $queue = [Collections.Generic.Queue[object]]::new()
    foreach ($v in $Values) { $queue.Enqueue($v) }
    function Get-Item {
        $v = $queue.Dequeue()
        if ($null -eq $v) { throw 'private-fixture' }
        $key = [pscustomobject]@{Value=$v}
        $key | Add-Member ScriptMethod GetValue { param($Name) if ($Name -ne '') { throw 'wrong value' }; $this.Value }
        $key
    }
    Get-AntigravityRegistryPaths
}

Scenario 'Handle an empty set of installation roots without building relative candidates' {
    Equal @(Roots) @()
    Equal @(Roots -Program 'C:\Applications') @('C:\Applications\Antigravity\Antigravity.exe')
}
