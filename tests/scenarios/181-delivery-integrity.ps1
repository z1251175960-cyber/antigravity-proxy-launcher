# Connect release-gate evidence to the files shipped in the portable ZIP

. (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
. (Join-Path $root 'scripts\ReleaseManifest.Common.ps1')
function Inventory([switch]$Source) {
    $map = Get-LauncherPackageMap
    $n = 1
    foreach ($name in $map.psbase.Keys) {
        $path = if ($Source) { $map[$name] } else { $name }
        [pscustomobject]@{path=$path;bytes=$n;sha256=('a'*64)}
        $n++
    }
}

Scenario 'Give source and portable inventories a common content fingerprint' {
    $fromSource = Get-PortableContentDigest @(Inventory -Source) -FromSource
    $fromZip = Get-PortableContentDigest @(Inventory)
    Equal $fromZip $fromSource
    Check ($fromZip -cmatch '^[a-f0-9]{64}$')
}

Scenario 'Include the portable guide rather than the repository front page' {
    $files = @(Inventory -Source)
    $original = Get-PortableContentDigest $files -FromSource
    $files += [pscustomobject]@{path='README.md';bytes=10;sha256=('f'*64)}
    Equal (Get-PortableContentDigest $files -FromSource) $original
    ($files | Where-Object path -eq 'docs/WINDOWS.md').sha256 = '1'*64
    Check ((Get-PortableContentDigest $files -FromSource) -cne $original)
}

Scenario 'Normalize the order of ZIP member metadata without reordering the input' {
    $files = @(Inventory)
    $original = Get-PortableContentDigest $files
    [array]::Reverse($files)
    Equal (Get-PortableContentDigest $files) $original
    Equal $files[0].path 'scripts/uninstall-auto.ps1'
}

Scenario 'Do not count source-only test scripts or historical release notes as runtime files' {
    $files = @(Inventory -Source)
    $original = Get-PortableContentDigest $files -FromSource
    foreach ($other in 'tests/Test-Launcher.ps1','docs/RELEASE-82.0.1.md','CHANGELOG.md') {
        $files += [pscustomobject]@{path=$other;bytes=1;sha256=('f'*64)}
    }
    Equal (Get-PortableContentDigest $files -FromSource) $original
    Reject { Get-PortableContentDigest $files } 'inventory count'
}

Scenario 'Include raw byte lengths even when a supplied digest remains constant' {
    $items = @(Inventory)
    $original = Get-PortableContentDigest $items
    $items[5].bytes++
    Check ((Get-PortableContentDigest $items) -cne $original)
}

Scenario 'Reject duplicate logical names before computing a portable summary' {
    $items = @(Inventory)
    $items[1].path = $items[0].path
    Reject { Get-PortableContentDigest $items } 'Duplicate payload inventory'
}

Scenario 'Require exact relative casing for every source mapping' {
    $items = @(Inventory -Source)
    $items[2].path = 'version'
    Reject { Get-PortableContentDigest $items -FromSource } 'Missing portable inventory entry: VERSION'
}

Scenario 'Allow either case for SHA hex but reject truncated or invalid input digests' {
    $items = @(Inventory)
    $original = Get-PortableContentDigest $items
    $items[4].sha256 = 'A'*64
    Equal (Get-PortableContentDigest $items) $original
    $items[4].sha256 = 'A'*63
    Reject { Get-PortableContentDigest $items } 'Invalid portable content hash'
}

Scenario 'Tie the reported builder fingerprint to a fresh verification of the written archive' {
    $path = Join-Path $temp 'first.zip'
    $built = & (Join-Path $root 'scripts\New-LauncherPackage.ps1') -OutputPath $path -AsJson | ConvertFrom-Json
    $report = & (Join-Path $root 'scripts\Test-LauncherPackage.ps1') -Path $path -ExpectedSha256 $built.sha256 -AsJson | ConvertFrom-Json
    Equal $report.portableContentSha256 $built.portableContentSha256
    Equal $report.portableContentSha256 (Get-PortableContentDigest $report.files)
    Check ($report.portableContentSha256 -cne $built.sha256)
}

Scenario 'Verify the final portable ZIP against a fully regenerated and pinned source manifest' {
    $file = Join-Path $temp 'complete.json'
    $path = Join-Path $temp 'complete.zip'
    $manifest = & (Join-Path $root 'scripts\New-ReleaseManifest.ps1') -Root $root -OutputPath $file | ConvertFrom-Json
    $hash = (Get-FileHash -LiteralPath $file).Hash
    $result = & (Join-Path $root 'scripts\Test-ReleaseManifest.ps1') -ManifestPath $file -ExpectedSha256 $hash -Root $root -RequireMatch
    $package = & (Join-Path $root 'scripts\New-LauncherPackage.ps1') -OutputPath $path
    Equal $result.valid $true
    Equal $result.pinned $true
    Equal $result.fileCount $manifest.files.Count
    Equal $result.version $package.version
    Equal $package.portableContentSha256 (Get-PortableContentDigest $manifest.files -FromSource)
    Equal $package.fileCount 12
}
