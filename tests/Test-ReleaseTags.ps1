[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'TestSupport.ps1')

# Never let an inherited Git override redirect this fixture to a real checkout.
foreach ($key in 'GIT_DIR','GIT_COMMON_DIR','GIT_WORK_TREE','GIT_OBJECT_DIRECTORY','GIT_INDEX_FILE','GIT_NAMESPACE') {
    if ([Environment]::GetEnvironmentVariable($key)) { throw "Unset $key before running isolated Git tests." }
}
$temp = New-LauncherTestDirectory
try {
    $scripts = New-Item -Path (Join-Path $temp 'scripts') -ItemType Directory
    $check = Join-Path $scripts.FullName 'Test-ReleaseMetadata.ps1'
    Copy-Item -LiteralPath (Join-Path $root 'scripts\Test-ReleaseMetadata.ps1') -Destination $check
    function Git-Fixture {
        $result = & git.exe -C $temp -c "core.hooksPath=$temp/disabled-hooks" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgSign=false -c tag.gpgSign=false @args
        if ($LASTEXITCODE) { throw "Fixture Git operation failed: $($args[0])" }
        $result
    }
    function Test-FixtureTag([string]$Version, [switch]$Reject) {
        Set-Content -LiteralPath (Join-Path $temp 'VERSION') -Value $Version -Encoding ASCII
        Set-Content -LiteralPath (Join-Path $temp 'CHANGELOG.md') -Value "## $Version - fixture" -Encoding ASCII
        try { $json = & $check -RequireTag -AsJson }
        catch {
            if (-not $Reject -or $_.Exception.Message -notmatch '^\{"versionMatches":true,') { throw }
            return ($_.Exception.Message | ConvertFrom-Json)
        }
        Assert (-not $Reject) "must reject invalid release tag v$Version"
        return ($json | ConvertFrom-Json)
    }

    Git-Fixture init -q
    Assert ((Test-Path -LiteralPath (Join-Path $temp '.git') -PathType Container) -and
        (Git-Fixture rev-parse --git-dir) -eq '.git') 'fixture owns the Git root'
    Git-Fixture commit --allow-empty -q -m 'old head'
    Git-Fixture tag -a v1.0.1 -m 'Release v1.0.1'
    Git-Fixture commit --allow-empty -q -m 'Release v1.0.2'
    $head = Git-Fixture rev-parse HEAD
    # A flattened checkout points the tag at the right commit. Even a
    # matching commit title must not stand in for the annotated tag object.
    Git-Fixture tag v1.0.2 $head
    Git-Fixture tag -a v1.0.3 -m 'Incorrect subject'
    Git-Fixture tag -a unrelated -m 'Release v1.0.4'
    Git-Fixture update-ref refs/tags/v1.0.4 (Git-Fixture rev-parse refs/tags/unrelated)
    Git-Fixture tag -a v1.0.5 -m 'Release v1.0.5'

    $missing = Test-FixtureTag '1.0.0' -Reject
    Assert (-not $missing.tagExists) 'absent tag'
    $stale = Test-FixtureTag '1.0.1' -Reject
    Assert ($stale.tagAnnotated -and -not $stale.tagMatchesHead) 'old target'
    $flat = Test-FixtureTag '1.0.2' -Reject
    Assert ($flat.tagType -eq 'commit' -and $flat.tagMatchesHead -and -not $flat.tagAnnotated) 'peeled checkout must fail'
    $badTitle = Test-FixtureTag '1.0.3' -Reject
    Assert ($badTitle.tagAnnotated -and -not $badTitle.tagSubjectContract) 'incorrect annotated tag title'
    $alias = Test-FixtureTag '1.0.4' -Reject
    Assert ($alias.tagMatchesHead -and $alias.tagSubjectContract -and -not $alias.tagObjectNameMatches) 'tag alias must fail'
    $valid = Test-FixtureTag '1.0.5'
    Assert ($valid.tagObject -eq (Git-Fixture rev-parse refs/tags/v1.0.5) -and $valid.tagObject -ne $head) 'separate tag object ID'
    Assert ($valid.tagCommit -eq $head -and $valid.tagObjectNameMatches -and $valid.tagMatchesHead) 'verified tag and target'
} finally { Remove-LauncherTestDirectory $temp }
Write-Host 'Git tag fixtures: annotated tag passed; missing, stale, flattened, wrong-title and alias refs rejected.'
