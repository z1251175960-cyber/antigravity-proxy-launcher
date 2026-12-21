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

Scenario 'Keep alternate user installation folders ahead of machine-wide choices' {
    $r = @(Roots 'C:\Local' 'D:\Apps' 'E:\Apps32')
    Equal $r.Count 5
    Equal $r[0] 'C:\Local\Programs\Antigravity\Antigravity.exe'
    Equal $r[1] 'C:\Local\Programs\Antigravity IDE\Antigravity.exe'
    Equal $r[4] 'E:\Apps32\Antigravity\Antigravity.exe'
}

Scenario 'Deduplicate platform aliases while preserving the first spelling' {
    Equal @(Roots '' 'C:\Tools' 'c:/TOOLS') @('C:\Tools\Antigravity\Antigravity.exe')
}

Scenario 'Read quoted registry paths as data without calling a shell' {
    $r = @(Registry-Values @('  "C:\Apps Here\Antigravity.exe"  ','D:\IDE\Antigravity.exe',$null))
    Equal $r @('C:\Apps Here\Antigravity.exe','D:\IDE\Antigravity.exe')
}

Scenario 'Reject registry command lines and values pointing to a different application' {
    Equal @(Registry-Values @('"C:\App\Antigravity.exe" --extra','C:\App\other.exe','C:\program.cmd')) @()
}

Scenario 'Do not follow registry-supplied network paths during automatic lookup' {
    Equal @(Registry-Values @('\\server\share\Antigravity.exe','relative\Antigravity.exe',42)) @()
}

Scenario 'Continue to the last registry view after missing earlier registrations' {
    Equal @(Registry-Values @($null,$null,'D:\Last\Antigravity.exe')) @('D:\Last\Antigravity.exe')
}

Scenario 'Skip nonexistent earlier files while keeping literal names in a later install' {
    $app = Join-Path $temp 'Antigravity.exe'
    [IO.File]::WriteAllText($app,'local fixture only')
    function Get-AntigravityInstallCandidates { Join-Path $temp 'absent\Antigravity.exe'; $app }
    Equal (Find-AntigravityPath) $app
}

Scenario 'Do not auto-select an unrelated file even if an inventory source returns it' {
    $unrelated = Join-Path $temp 'other.exe'
    [IO.File]::WriteAllText($unrelated,'fixture only')
    function Get-AntigravityInstallCandidates { $unrelated }
    Reject { Find-AntigravityPath } 'not found'
}

Scenario 'Keep explicit executable resolution independent of automatic search failures' {
    function Get-AntigravityInstallCandidates { throw 'must not be enumerated' }
    $app = Join-Path $temp 'Antigravity.exe'
    [IO.File]::WriteAllText($app,'fixture only')
    Equal (Find-AntigravityPath $app) $app
}
