[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')
$builder = Join-Path $root 'scripts\New-LauncherPackage.ps1'
$temp = New-LauncherTestDirectory
$server = $null
try {
    $package = Join-Path $temp 'release files\windows.zip'
    $metadata = & $builder -OutputPath $package -AsJson | ConvertFrom-Json
    Assert ($metadata.fileCount -eq 12 -and $metadata.sha256 -eq (Get-FileHash -LiteralPath $package).Hash) 'portable package digest'
    $rejected = $false
    try { $null = & $builder -OutputPath $package }
    catch { $rejected = $_.Exception.Message -like 'Refusing to overwrite*' }
    Assert ($rejected -and $metadata.sha256 -eq (Get-FileHash -LiteralPath $package).Hash) 'a second build must not overwrite an existing ZIP'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($package)
    try {
        $paths = @($archive.Entries | ForEach-Object { $_.FullName })
        Assert ($paths.Count -eq $metadata.fileCount) 'packaged entry count'
        foreach ($path in $paths) {
            Assert ($path -cmatch '^(?:LICENSE|VERSION|README\.md|launcher\.example\.json|scripts/[a-zA-Z.-]+\.ps1)\z') 'safe relative package paths only'
        }
        Assert ($paths -contains 'scripts/ProxyDiagnostics.ps1' -and $paths -contains 'scripts/ProxyLauncher.Common.ps1') 'runtime dependencies included'
        Assert (-not ($paths -match 'maintenance|\.bak|launcher\.local|^tests/')) 'no local files or historical tests'
    } finally { $archive.Dispose() }
    $expanded = Join-Path $temp 'unpacked without git'
    [IO.Compression.ZipFile]::ExtractToDirectory($package, $expanded)
    foreach ($name in $paths) {
        $source = if ($name -eq 'README.md') { 'docs/WINDOWS.md' } else { $name }
        $before = (Get-FileHash -LiteralPath (Join-Path $root $source)).Hash
        $after = (Get-FileHash -LiteralPath (Join-Path $expanded $name)).Hash
        Assert ($before -ceq $after) "ZIP round-trip must preserve $name"
    }
    $server = Start-LoopbackFixture
    $options = @{ Proxy = $server.Candidate.Uri.AbsoluteUri; AllowRemoteProxy = $true; AsJson = $true }
    $launcher = Join-Path $expanded 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    $status = Join-Path $expanded 'scripts\Get-AntigravityProxyStatus.ps1'
    $launch = & $launcher -ValidateOnly @options | ConvertFrom-Json
    $row = & $status -SkipAppCheck @options | ConvertFrom-Json
    Assert ($launch.validateOnly -and $launch.version -eq $metadata.version -and $row.healthy -and $row.version -eq $metadata.version) 'unpacked launcher and status run without a checkout'
    Assert ($server.Requests.Count -eq 2) 'unpacked scripts use the isolated server once each'
} finally {
    if ($server) { Stop-LoopbackFixture $server }
    Remove-LauncherTestDirectory $temp
}
Write-Host 'Portable ZIP round-trip and extracted launcher checks passed.'
