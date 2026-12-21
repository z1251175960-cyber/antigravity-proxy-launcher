[CmdletBinding()]
param(
    [string]$Root = '',
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path $PSScriptRoot -Parent }
$Root = (Resolve-Path -LiteralPath $Root).Path
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'RepositoryHealth.Common.ps1')
$git = Get-Command git.exe -ErrorAction SilentlyContinue
if (-not $git) { throw 'git.exe is required for repository health reporting.' }

function Invoke-GitText([string[]]$Arguments) {
    $savedErrorActionPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $output = @(& $git.Source -C $Root @Arguments 2>$null)
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $savedErrorActionPreference
    }
    if ($exitCode -ne 0) { return '' }
    return ($output -join "`n").Trim()
}

if ((Invoke-GitText @('rev-parse','--is-inside-work-tree')) -cne 'true' -or
    (Invoke-GitText @('rev-parse','--show-prefix'))) {
    throw 'Root must be a Git checkout root.'
}
$head = Invoke-GitText @('rev-parse','--verify','HEAD^{commit}')
if (-not $head) { throw 'Repository health requires an existing HEAD commit.' }
$dirty = @(& $git.Source -C $Root status --porcelain --untracked-files=all 2>$null)
if ($LASTEXITCODE) { throw 'Cannot determine working tree status.' }
$tags = @(& $git.Source -C $Root tag --list 'v*' 2>$null)
if ($LASTEXITCODE) { throw 'Cannot load repository tags.' }
$versions = @($tags | Where-Object { $_ -cmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z' })
$upstreamHead = Invoke-GitText @('rev-parse','--verify','refs/remotes/upstream/main^{commit}')
$originHead = Invoke-GitText @('rev-parse','--verify','refs/remotes/origin/main^{commit}')
$originUrl = Invoke-GitText @('remote', 'get-url', 'origin')
$upstreamUrl = Invoke-GitText @('remote', 'get-url', 'upstream')
$headTags = @(& $git.Source -C $Root tag --points-at HEAD 2>$null)
$behindUpstream = $null
$aheadOfUpstream = $null
if ($upstreamHead) {
    $divergence = Invoke-GitText @('rev-list', '--left-right', '--count', 'refs/remotes/upstream/main...HEAD')
    if ($divergence -match '^\s*(?<behind>\d+)\s+(?<ahead>\d+)\s*$') {
        $behindUpstream = [int]$Matches.behind
        $aheadOfUpstream = [int]$Matches.ahead
    }
}
$upstreamRelation = if (-not $upstreamHead -or $null -eq $aheadOfUpstream -or $null -eq $behindUpstream) { 'unavailable' }
elseif ($aheadOfUpstream -eq 0 -and $behindUpstream -eq 0) { 'in_sync' }
elseif ($aheadOfUpstream -gt 0 -and $behindUpstream -eq 0) { 'ahead' }
elseif ($aheadOfUpstream -eq 0 -and $behindUpstream -gt 0) { 'behind' }
else { 'diverged' }
$remoteProvenance = if ($originUrl -and $upstreamUrl) { 'origin_and_upstream' }
elseif ($originUrl) { 'origin_only' }
else { 'unavailable' }
$result = [pscustomobject]@{
    root = $Root
    version = Get-LauncherVersion -Root $Root
    head = $head
    remoteStateScope = 'local_tracking_refs'
    headMatchesOrigin = if ($originHead) { $head -ceq $originHead } else { $null }
    branch = Invoke-GitText @('branch', '--show-current')
    upstreamHead = if ($upstreamHead) { $upstreamHead } else { $null }
    upstreamAvailable = [bool]$upstreamHead
    behindUpstream = $behindUpstream
    aheadOfUpstream = $aheadOfUpstream
    originHead = if ($originHead) { $originHead } else { $null }
    originAvailable = [bool]$originHead
    originUrl = ConvertTo-RepositoryDisplayUrl $originUrl
    upstreamUrl = ConvertTo-RepositoryDisplayUrl $upstreamUrl
    remoteProvenance = $remoteProvenance
    cleanTree = [bool]($dirty.Count -eq 0)
    dirtyCount = $dirty.Count
    trackedFileCount = @(& $git.Source -C $Root ls-files 2>$null).Count
    tagCount = $tags.Count
    versionTagCount = $versions.Count
    latestTag = if ($versions.Count) { $versions | Sort-Object { try { [Version]($_ -replace '^v','') } catch { [Version]'0.0.0' } } -Descending | Select-Object -First 1 } else { $null }
    headTags = @($headTags)
    headTagged = [bool]($headTags.Count -gt 0)
    upstreamRelation = $upstreamRelation
}
if ($AsJson) { $result | ConvertTo-Json -Depth 4 } else { $result | Format-List }
