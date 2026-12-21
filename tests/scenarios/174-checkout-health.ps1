# Make checkout health distinguish local refs, root validity and origin state

. (Join-Path $root 'tests\GitHealthFixture.ps1')
$health = Join-Path $root 'scripts\Get-RepositoryHealth.ps1'
function Git-In([string]$Directory) { Invoke-HealthFixtureGit $Directory $args }
function Inspect-Tree([string]$Directory) { & $health -Root $Directory -AsJson | ConvertFrom-Json }

Scenario 'Reject a plain source folder rather than returning an empty clean repository' {
    $dir = Join-Path $temp 'no-git'
    $null = [IO.Directory]::CreateDirectory($dir)
    [IO.File]::WriteAllText((Join-Path $dir 'VERSION'),'1.2.3')
    Reject { Inspect-Tree $dir } 'Git checkout root'
}
