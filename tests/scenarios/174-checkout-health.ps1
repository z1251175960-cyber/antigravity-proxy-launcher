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

Scenario 'Reject a nested folder with a VERSION file and a Git ancestor' {
    $dir = New-HealthFixture $temp
    $sub = Join-Path $dir 'sub'
    $null = [IO.Directory]::CreateDirectory($sub)
    [IO.File]::WriteAllText((Join-Path $sub 'VERSION'),'1.0.0')
    Reject { Inspect-Tree $sub } 'Git checkout root'
}

Scenario 'Return an explicit error for an unborn branch with no history' {
    $dir = Join-Path $temp 'unborn'
    $null = [IO.Directory]::CreateDirectory($dir)
    Git-In $dir init -q
    Reject { Inspect-Tree $dir } 'HEAD commit'
}

Scenario 'Treat a missing origin tracking reference as unknown rather than a mismatch' {
    $r = Inspect-Tree (New-HealthFixture $temp)
    Equal $r.originAvailable $false
    Equal $r.headMatchesOrigin $null
    Equal $r.remoteStateScope 'local_tracking_refs'
    Equal $r.upstreamRelation 'unavailable'
}

Scenario 'Require real tracking refs instead of branches named after remotes' {
    $dir = New-HealthFixture $temp
    Git-In $dir branch origin/main
    Git-In $dir branch upstream/main
    $r = Inspect-Tree $dir
    Equal $r.originAvailable $false
    Equal $r.upstreamAvailable $false
}

Scenario 'Recognize a locally synchronized fork and upstream without network traffic' {
    $dir = New-HealthFixture $temp
    Git-In $dir update-ref refs/remotes/origin/main HEAD
    Git-In $dir update-ref refs/remotes/upstream/main HEAD
    $r = Inspect-Tree $dir
    Equal $r.headMatchesOrigin $true
    Equal $r.upstreamRelation 'in_sync'
    Equal $r.behindUpstream 0
    Equal $r.aheadOfUpstream 0
}

Scenario 'Detect a local commit ahead of the cached fork and upstream refs' {
    $dir = New-HealthFixture $temp
    Git-In $dir update-ref refs/remotes/origin/main HEAD
    Git-In $dir update-ref refs/remotes/upstream/main HEAD
    Git-In $dir commit -q --allow-empty -m second
    $r = Inspect-Tree $dir
    Equal $r.headMatchesOrigin $false
    Equal $r.aheadOfUpstream 1
    Equal $r.upstreamRelation 'ahead'
}

Scenario 'Count untracked files individually while keeping their names out of JSON' {
    $dir = New-HealthFixture $temp
    $sub = Join-Path $dir 'private-fixture'
    $null = [IO.Directory]::CreateDirectory($sub)
    foreach ($name in 'first.txt','second.txt') { [IO.File]::WriteAllText((Join-Path $sub $name),'x') }
    $r = Inspect-Tree $dir
    Equal $r.cleanTree $false
    Equal $r.dirtyCount 2
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Exclude aliases and four-part tags from numeric latest-version selection' {
    $dir = New-HealthFixture $temp
    foreach ($tag in 'v1.0.9','v1.0.10','v9.0.0.1','v9.0.0-rc') { Git-In $dir tag $tag }
    $r = Inspect-Tree $dir
    Equal $r.latestTag 'v1.0.10'
    Equal $r.tagCount 4
    Equal $r.versionTagCount 2
}

Scenario 'Keep a detached release tag visible without claiming a current branch' {
    $dir = New-HealthFixture $temp
    Git-In $dir tag -a v1.0.0 -m 'Release v1.0.0'
    Git-In $dir checkout -q --detach HEAD
    $r = Inspect-Tree $dir
    Equal $r.branch ''
    Equal $r.headTags @('v1.0.0')
    Equal $r.headTagged $true
    Equal $r.cleanTree $true
}
