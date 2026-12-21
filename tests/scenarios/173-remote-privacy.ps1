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
