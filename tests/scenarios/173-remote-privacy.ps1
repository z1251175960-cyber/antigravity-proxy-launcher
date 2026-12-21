# Fix repository health reports that could print credentials from Git URLs

. (Join-Path $root 'tests\GitHealthFixture.ps1')
. (Join-Path $root 'scripts\RepositoryHealth.Common.ps1')
function Mask([string]$Remote) {
    $shown = ConvertTo-RepositoryDisplayUrl $Remote
    Check ($shown -notmatch 'private-fixture')
    $shown
}

Scenario 'Keep simple GitHub HTTPS names recognizable to maintainers' {
    $url = 'https://github.com/owner-name/project_name.git'
    Equal (Mask $url) $url
    Equal (Mask 'https://github.com/Org/Repo') 'https://github.com/Org/Repo'
}

Scenario 'Preserve both common non-secret Git SSH spellings' {
    foreach ($url in 'git@github.com:org/repo.git','ssh://git@github.com/org/repo.git') {
        Equal (Mask $url) $url
    }
}

Scenario 'Do not render usernames, passwords or token-only URL authorities' {
    foreach ($url in 'https://private-fixture@github.com/org/repo','https://user:private-fixture@github.com/org/repo') {
        Equal (Mask $url) '[configured]'
    }
}

Scenario 'Suppress both query and fragment values without trying to parse secrets' {
    Equal (Mask 'https://github.com/org/repo?code=private-fixture') '[configured]'
    Equal (Mask 'https://github.com/org/repo#private-fixture') '[configured]'
}

Scenario 'Do not disclose local paths or custom server addresses' {
    foreach ($url in 'D:\private-fixture\repo','file:///C:/private-fixture/repo','ssh://private-fixture.test/project') {
        Equal (Mask $url) '[configured]'
    }
}

Scenario 'Anchor the GitHub authority rather than accepting suffix and prefix lookalikes' {
    Equal (Mask 'https://github.com.private-fixture.test/org/repo') '[configured]'
    Equal (Mask 'https://private-fixture.github.com/org/repo') '[configured]'
}

Scenario 'Avoid printing unexpected path segments and percent-encoded text' {
    Equal (Mask 'https://github.com/org/repo/private-fixture') '[configured]'
    Equal (Mask 'https://github.com/org/%70rivate-fixture') '[configured]'
}

Scenario 'Reject multiple records and control characters as one unsafe display value' {
    Equal (Mask "https://github.com/org/repo`nprivate-fixture") '[configured]'
    Equal (Mask "https://github.com/org/repo`n") '[configured]'
}

Scenario 'Distinguish absent remotes from configured but hidden locations' {
    Equal (ConvertTo-RepositoryDisplayUrl '') $null
    Equal (ConvertTo-RepositoryDisplayUrl $null) $null
    Equal (Mask 'git@private-fixture:project') '[configured]'
}

Scenario 'Prove the command sanitizes both actual remotes in a temporary Git repository' {
    $dir = New-HealthFixture $temp
    Invoke-HealthFixtureGit $dir @('remote','add','origin','https://private-fixture@github.com/org/repo.git')
    Invoke-HealthFixtureGit $dir @('remote','add','upstream','https://github.com/org/repo?private-fixture')
    $raw = & (Join-Path $root 'scripts\Get-RepositoryHealth.ps1') -Root $dir -AsJson
    Check ($raw -notmatch 'private-fixture')
    $r = $raw | ConvertFrom-Json
    Equal $r.originUrl '[configured]'
    Equal $r.upstreamUrl '[configured]'
    Equal $r.remoteProvenance 'origin_and_upstream'
}
