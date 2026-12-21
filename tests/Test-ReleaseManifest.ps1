[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'TestSupport.ps1')

$manifestScript = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
$manifestText = & $manifestScript
$manifestJson = $manifestText | ConvertFrom-Json
Assert ($manifestJson.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'release manifest version'
Assert (@($manifestJson.files).Count -gt 5) 'release manifest file inventory'
Assert ($manifestJson.schemaVersion -eq 2 -and $manifestJson.deterministic -and $manifestJson.fileCount -eq @($manifestJson.files).Count -and $manifestJson.contentSha256 -match '^[0-9a-f]{64}$' -and $null -eq $manifestJson.generatedAtUtc) 'deterministic release manifest metadata'
$timestampJson = @(& $manifestScript -IncludeGeneratedAtUtc)
$timestampManifest = ($timestampJson -join "`n") | ConvertFrom-Json
Assert (-not $timestampManifest.deterministic -and $timestampManifest.generatedAtUtc -and ($timestampJson -join "`n") -match '"generatedAtUtc"\s*:\s*"[^" ]+Z"') 'timestamped release manifest opt-in contract'
Assert (-not (@($manifestJson.files).path -contains 'launcher.local.json')) 'manifest must exclude local configuration'
Assert (-not (@($manifestJson.files).path | Where-Object { $_ -match '(^|/)output(/|$)' })) 'manifest must exclude output artifacts'
Assert (-not (@($manifestJson.files).path | Where-Object { $_ -match '^[A-Za-z]:' })) 'manifest paths must be relative'
$manifestPaths = @($manifestJson.files | ForEach-Object { [string]$_.path })
Assert (-not ($manifestPaths | Where-Object { $_ -notmatch '^[^/]+(?:/[^/]+)*$' -or $_ -match '(^|/)\.\.?(/|$)|[\r\n]|\\' })) 'manifest paths must be normalized slash-separated names'
for ($i = 1; $i -lt $manifestPaths.Count; $i++) {
    Assert ([StringComparer]::Ordinal.Compare($manifestPaths[$i-1], $manifestPaths[$i]) -lt 0) 'manifest paths must have strict ordinal order'
}
$canonicalManifest = (($manifestJson.files | ForEach-Object { '{0}|{1}|{2}' -f $_.path, $_.bytes, $_.sha256 }) -join "`n") + "`n"
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $manifestDigest = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonicalManifest))).Replace('-', '').ToLowerInvariant()
    Assert ($manifestDigest -eq $manifestJson.contentSha256) 'manifest content digest must use LF canonicalization'
} finally { $sha.Dispose() }

# Exercise the real file writer under an excluded parent, including HTML
# escapes, a wildcard and a non-ASCII name, without writing in the checkout.
$fixture = New-LauncherTestDirectory
try {
    # The release gate supplies -Root. Also exercise the standalone -File
    # path, where Windows PowerShell binds parameters before PSScriptRoot
    # is available. Use an unrelated working directory to rule out CWD.
    $enginePath = (Get-Process -Id $PID).Path
    $reference = Join-Path $fixture 'source.json'
    [IO.File]::WriteAllText($reference, $manifestText, [Text.UTF8Encoding]::new($false))
    $expectedHash = (Get-FileHash -LiteralPath $reference -Algorithm SHA256).Hash
    $native = @('-NoLogo','-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-File')
    Push-Location -LiteralPath $fixture
    try {
        $raw = & $enginePath @native (Join-Path $root 'scripts\Test-ScenarioIndex.ps1') -AsJson
        Assert ($LASTEXITCODE -eq 0) 'standalone scenario index without -Root'
        $index = $raw | ConvertFrom-Json
        Assert ($index.valid -and $index.version -ceq $manifestJson.version -and $index.cases -gt 0 -and $index.cases -eq $index.releaseNotes) 'standalone index reported the wrong source tree'
        $raw = & $enginePath @native (Join-Path $root 'scripts\Test-ReleaseManifest.ps1') -ManifestPath $reference -ExpectedSha256 $expectedHash -RequireMatch -AsJson
        Assert ($LASTEXITCODE -eq 0) 'standalone manifest check without -Root'
        $verified = $raw | ConvertFrom-Json
        Assert ($verified.valid -and $verified.pinned -and $verified.contentSha256 -ceq $manifestJson.contentSha256) 'standalone manifest compared the wrong source tree'
        Write-Host 'Standalone scenario and manifest checks passed without -Root.'
    } finally { Pop-Location }

    $nested = Join-Path $fixture 'output\repo'
    $report = Join-Path $nested 'dist\custom.json'
    $special = "Z&'[$([char]0x03b2)].txt"
    foreach ($file in @('VERSION', $special, 'agit/visible', '.github/check.yml', 'output/private', 'bin/output/private',
        '.git/private', 'local/launcher.local.json', 'release-manifest.json', 'old.bak', 'old.bak.2', 'old.test.vbs')) {
        $path = Join-Path $nested $file
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        [IO.File]::WriteAllText($path, '1.2.3')
    }
    $expectedPaths = @('.github/check.yml', 'VERSION', $special, 'agit/visible')
    $firstHash = $null
    foreach ($engine in @('powershell.exe', 'pwsh.exe')) {
        $runtime = Get-Command $engine -ErrorAction SilentlyContinue
        if (-not $runtime) { continue }
        foreach ($iteration in 1,2) {
            $null = & $runtime.Source -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript -Root $nested -OutputPath $report
            Assert ($LASTEXITCODE -eq 0) "$engine manifest writer exit code"
            $bytes = [IO.File]::ReadAllBytes($report)
            Assert ($bytes[0] -eq 123 -and $bytes[-1] -eq 10 -and $bytes[-2] -eq 125) "$engine BOM-free UTF-8 with one LF"
            $json = [Text.UTF8Encoding]::new($false, $true).GetString($bytes) | ConvertFrom-Json
            Assert ($json.fileCount -eq $expectedPaths.Count -and ($json.files.path -join '|') -ceq ($expectedPaths -join '|')) "$engine relative exclusions and output self-exclusion"
            $fileHash = (Get-FileHash -LiteralPath $report -Algorithm SHA256).Hash
            if (-not $firstHash) { $firstHash = $fileHash }
            Assert ($fileHash -ceq $firstHash) "$engine run $iteration manifest disk bytes must match across hosts"
        }
    }
    Assert ($null -ne $firstHash) 'at least one host must generate a manifest'
} finally {
    Remove-LauncherTestDirectory $fixture
}
Write-Host 'Release manifest checks passed.'
