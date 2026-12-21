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
