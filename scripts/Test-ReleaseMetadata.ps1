[CmdletBinding()]
param(
    [string]$ExpectedVersion = '',
    [string]$TagName = '',
    [switch]$RequireTag,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$version = (Get-Content -LiteralPath (Join-Path $root 'VERSION') -Raw).Trim()
if (-not $ExpectedVersion) { $ExpectedVersion = $version }
if (-not $TagName) { $TagName = "v$ExpectedVersion" }
$changelog = Get-Content -LiteralPath (Join-Path $root 'CHANGELOG.md') -Raw
$git = Get-Command git.exe -ErrorAction SilentlyContinue
$tagCommit = $null
$tagType = $null
$tagSubject = $null
$headCommit = $null
if ($git) {
    & $git.Source -C $root show-ref --verify --quiet "refs/tags/$TagName" 2>$null
    if ($LASTEXITCODE -eq 0) {
        try { $tagCommit = ((& $git.Source -C $root rev-parse --verify "refs/tags/$TagName^{commit}" 2>$null) -join '').Trim() } catch { $tagCommit = $null }
        try { $tagType = ((& $git.Source -C $root cat-file -t "refs/tags/$TagName" 2>$null) -join '').Trim() } catch { $tagType = $null }
        try { $tagSubject = ((& $git.Source -C $root for-each-ref '--format=%(subject)' "refs/tags/$TagName" 2>$null) -join '').Trim() } catch { $tagSubject = $null }
    }
    try { $headCommit = ((& $git.Source -C $root rev-parse HEAD 2>$null) -join '').Trim() } catch { $headCommit = $null }
}
$result = [pscustomobject]@{
    versionMatches = [bool]($version -eq $ExpectedVersion -and $version -match '^\d+\.\d+\.\d+$')
    changelogEntry = [bool]($changelog -match "(?m)^## $([regex]::Escape($ExpectedVersion)) - ")
    tagName = $TagName
    tagNameMatchesVersion = [bool]($TagName -ceq "v$ExpectedVersion")
    tagExists = [bool]$tagCommit
    tagType = if ($tagType) { $tagType } else { $null }
    tagAnnotated = [bool]($tagType -eq 'tag')
    tagSubject = if ($tagSubject) { $tagSubject } else { $null }
    tagCommit = if ($tagCommit) { $tagCommit } else { $null }
    headCommit = if ($headCommit) { $headCommit } else { $null }
    tagMatchesHead = [bool]($tagCommit -and $headCommit -and $tagCommit -eq $headCommit)
    tagSubjectContract = [bool]($tagSubject -ceq "Release $TagName")
}
if (-not $result.versionMatches -or -not $result.changelogEntry) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
if ($RequireTag -and (-not $result.tagExists -or -not $result.tagMatchesHead -or $result.tagType -ne 'tag' -or -not $result.tagNameMatchesVersion -or -not $result.tagSubjectContract)) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
if ($AsJson) { $result | ConvertTo-Json -Depth 4 } else { $result | Format-List }
