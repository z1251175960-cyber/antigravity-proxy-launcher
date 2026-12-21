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
$tagObject = $null
$tagObjectName = $null
$tagCommit = $null
$tagType = $null
$tagSubject = $null
$headCommit = $null
if ($git) {
    # Obtain the ref, tag header and direct target from the same object.
    # A matching HEAD alone is not evidence of an annotated release.
    $ref = "refs/tags/$TagName"
    $format = '--format=%(refname)%09%(objectname)%09%(objecttype)%09%(tag)%09%(*objecttype)%09%(*objectname)%09%(subject)'
    $rows = @(& $git.Source -C $root for-each-ref $format $ref 2>$null | Where-Object {
        $_.StartsWith($ref + [char]9, [StringComparison]::Ordinal)
    })
    if ($LASTEXITCODE -eq 0 -and $rows.Count -eq 1) {
        $fields = $rows[0] -split "`t", 7
        $tagObject = $fields[1]
        $tagType = $fields[2]
        $tagSubject = $fields[6]
        if ($tagType -eq 'tag') {
            $tagObjectName = $fields[3]
            if ($fields[4] -eq 'commit') { $tagCommit = $fields[5] }
        } elseif ($tagType -eq 'commit') {
            $tagCommit = $tagObject
        }
    }
    try { $headCommit = ((& $git.Source -C $root rev-parse HEAD 2>$null) -join '').Trim() } catch { $headCommit = $null }
}
$result = [pscustomobject]@{
    versionMatches = [bool]($version -eq $ExpectedVersion -and $version -match '^\d+\.\d+\.\d+$')
    changelogEntry = [bool]($changelog -match "(?m)^## $([regex]::Escape($ExpectedVersion)) - ")
    tagName = $TagName
    tagNameMatchesVersion = [bool]($TagName -ceq "v$ExpectedVersion")
    tagExists = [bool]$tagObject
    tagObject = $tagObject
    tagObjectName = $tagObjectName
    tagObjectNameMatches = [bool]($tagObjectName -and $tagObjectName -ceq $TagName)
    tagType = if ($tagType) { $tagType } else { $null }
    tagAnnotated = [bool]($tagType -eq 'tag')
    tagSubject = if ($tagSubject) { $tagSubject } else { $null }
    tagCommit = if ($tagCommit) { $tagCommit } else { $null }
    headCommit = if ($headCommit) { $headCommit } else { $null }
    tagMatchesHead = [bool]($tagCommit -and $headCommit -and $tagCommit -eq $headCommit)
    tagSubjectContract = [bool]($tagSubject -ceq "Release $TagName")
}
if (-not $result.versionMatches -or -not $result.changelogEntry) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
if ($RequireTag -and (-not $result.tagExists -or -not $result.tagMatchesHead -or
    -not $result.tagAnnotated -or -not $result.tagNameMatchesVersion -or
    -not $result.tagObjectNameMatches -or -not $result.tagSubjectContract)) {
    throw ($result | ConvertTo-Json -Depth 4 -Compress)
}
if ($AsJson) { $result | ConvertTo-Json -Depth 4 } else { $result | Format-List }
