# Prevent a manifest output from overwriting unrelated data

$dir = Join-Path $temp 'repo'
$null = [IO.Directory]::CreateDirectory($dir)
[IO.File]::WriteAllText((Join-Path $dir 'VERSION'),'12.3.4')
$gen = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
function Write-TestReport([string]$Path) { & $gen -Root $dir -OutputPath $Path }

Scenario 'Write a new file through a staged rename without leaving any temporary files' {
    $report = Join-Path $temp 'exports\fresh.json'
    $json = Write-TestReport $report
    Equal ([IO.File]::ReadAllText($report)) ($json + "`n")
    Equal @([IO.Directory]::GetFiles((Join-Path $temp 'exports'))) @($report)
}

Scenario 'Prevent accidental use of VERSION or PowerShell source as a report location' {
    foreach ($name in 'VERSION','run.ps1','file.json.tmp') {
        Reject { Write-TestReport (Join-Path $dir $name) } 'JSON file'
    }
    Equal ([IO.File]::ReadAllText((Join-Path $dir 'VERSION'))) '12.3.4'
}

Scenario 'Keep both application config paths reserved even before those files exist' {
    foreach ($leaf in 'LAUNCHER.LOCAL.JSON','launcher.example.json') {
        Reject { Write-TestReport (Join-Path $dir $leaf) } 'Reserved manifest'
    }
}

Scenario 'Do not create paths inside Git bookkeeping directories' {
    Reject { Write-TestReport (Join-Path $dir '.git\report.json') } 'Reserved manifest'
    Check (-not [IO.Directory]::Exists((Join-Path $dir '.git')))
}

Scenario 'Reject unrelated JSON at the destination and preserve its original bytes' {
    $report = Join-Path $temp 'existing.json'
    [IO.File]::WriteAllText($report,'private-fixture')
    Reject { Write-TestReport $report } 'Refusing to overwrite'
    Equal ([IO.File]::ReadAllText($report)) 'private-fixture'
}

Scenario 'Do not accept a different document just because its byte count matches' {
    $report = Join-Path $temp 'changed.json'
    $null = Write-TestReport $report
    $bytes = [IO.File]::ReadAllBytes($report)
    $bytes[0] = 32
    [IO.File]::WriteAllBytes($report,$bytes)
    Reject { Write-TestReport $report } 'Refusing to overwrite'
    Equal ([int][IO.File]::ReadAllBytes($report)[0]) 32
}

Scenario 'Do not rewrite even the timestamp of an identical deterministic report' {
    $report = Join-Path $temp 'same.json'
    $first = Write-TestReport $report
    [IO.File]::SetLastWriteTimeUtc($report,[datetime]'2001-01-01')
    $stamp = [IO.File]::GetLastWriteTimeUtc($report)
    Equal (Write-TestReport $report) $first
    Equal ([IO.File]::GetLastWriteTimeUtc($report)) $stamp
}

Scenario 'Exclude an in-tree literal destination on both first generation and replay' {
    $report = Join-Path $dir 'reports\my [1].JSON'
    $first = Write-TestReport $report
    Equal (Write-TestReport $report) $first
    Equal ($first | ConvertFrom-Json).fileCount 1
}

Scenario 'Keep an existing directory ending in json unchanged' {
    $folder = Join-Path $temp 'directory.json'
    $null = [IO.Directory]::CreateDirectory($folder)
    Reject { Write-TestReport $folder } 'Refusing to overwrite'
    Check ([IO.Directory]::Exists($folder))
}

Scenario 'Require a fresh filename when contents change between builds' {
    $dir = Join-Path $temp 'changing'
    $null = [IO.Directory]::CreateDirectory($dir)
    [IO.File]::WriteAllText((Join-Path $dir 'VERSION'),'12.3.4')
    $report = Join-Path $temp 'before.json'
    $first = Write-TestReport $report
    [IO.File]::WriteAllText((Join-Path $dir 'file.txt'),'hello')
    Reject { Write-TestReport $report } 'Refusing to overwrite'
    Equal ([IO.File]::ReadAllText($report)) ($first + "`n")
    Equal ((Write-TestReport (Join-Path $temp 'after.json')) | ConvertFrom-Json).fileCount 2
}
