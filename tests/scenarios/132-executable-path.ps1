# Fix path disclosure and unsafe executable lookup in explicit app selection

$folder = Join-Path $temp 'fixture [1]'
$null = [IO.Directory]::CreateDirectory($folder)
$file = Join-Path $folder 'Antigravity.exe'

Scenario 'Omit private directory names from missing executable errors' {
    $path = Join-Path $temp 'private-fixture\Antigravity.exe'
    Reject { Find-AntigravityPath $path } 'not found'
    Equal (Get-LauncherErrorCode 'Antigravity.exe not found at the supplied AppPath.') 'app_not_found'
}

Scenario 'Resolve a literal application path containing brackets and spaces' {
    [IO.File]::WriteAllText($file,'fixture')
    Equal (Find-AntigravityPath $file) $file
}

Scenario 'Permit canonical Windows paths using either slash style' {
    Equal (Test-AntigravityExecutableName 'D:/Program Files/IDE/Antigravity.exe') $true
    Equal (Test-AntigravityExecutableName 'D:\Apps\ANTIGRAVITY.EXE') $true
}

Scenario 'Validate UNC structure without contacting a share' {
    Equal (Test-AntigravityExecutableName '\\server\share\Apps\Antigravity.exe') $true
    Equal (Test-AntigravityExecutableName '\\server\Antigravity.exe') $false
    Equal (Test-AntigravityExecutableName '\\.\share\Antigravity.exe') $false
}

Scenario 'Disable path traversal and ambiguous trailing dot or space segments' {
    foreach ($x in '..','.','app.','app ') { Equal (Test-AntigravityExecutableName "D:\$x\Antigravity.exe") $false }
}

Scenario 'Reject control characters before any provider call' {
    function Get-Item { throw 'private-fixture' }
    foreach ($c in 0,9,10,13,127) { Reject { Find-AntigravityPath ('D:\private-fixture'+[char]$c+'\Antigravity.exe') } 'absolute path' }
}

Scenario 'Reject command tails, alternate filenames and alternate data streams' {
    foreach ($x in 'Antigravity.exe.old','Antigravity.exe -x','Antigravity.cmd','Antigravity.exe:stream') {
        Equal (Test-AntigravityExecutableName "C:\App\$x") $false
    }
}

Scenario 'Require a file even when a directory is named Antigravity.exe' {
    $path = Join-Path $temp 'Antigravity.exe'
    $null = [IO.Directory]::CreateDirectory($path)
    Reject { Find-AntigravityPath $path } 'not found'
}

Scenario 'Sanitize an access exception even under verbose lookup' {
    function Get-Item { throw 'private-fixture' }
    $v = try { Find-AntigravityPath 'C:\private-fixture\Antigravity.exe' -Verbose 4>&1 } catch { $_.Exception.Message }
    Check ("$v" -notmatch 'private-fixture')
    Check ("$v" -match 'not found')
}

Scenario 'Keep JSON launcher error output free of a supplied local path' {
    $tool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    $raw = & $tool -NoConfig -ValidateOnly -AppPath (Join-Path $temp 'private-fixture\Antigravity.exe') -Proxy invalid -AsJson
    Equal ($raw | ConvertFrom-Json).errorCode 'app_not_found'
    Check ("$raw" -notmatch 'private-fixture')
}
