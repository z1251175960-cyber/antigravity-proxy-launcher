# Schema 2 hashes raw file bytes, with paths ordered by ordinal code units.
function Get-ManifestContentDigest {
    param([object[]]$Files)
    $canonical = (($Files | ForEach-Object {
        '{0}|{1}|{2}' -f $_.path, $_.bytes.ToString([Globalization.CultureInfo]::InvariantCulture), $_.sha256
    }) -join "`n") + "`n"
    $digest = [Security.Cryptography.SHA256]::Create()
    try {
        return [BitConverter]::ToString($digest.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonical))).Replace('-', '').ToLowerInvariant()
    } finally { $digest.Dispose() }
}

function Get-ManifestIndex {
    param([object[]]$Files)
    $index = [Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $previous = ''
    foreach ($row in $Files) {
        $name = $row.path
        if ($name -isnot [string] -or -not $name -or $name -match '[|:\\\x00-\x1F]|(^|/)(?:\.{1,2})?(/|$)') {
            throw 'Invalid manifest entry path.'
        }
        if ([StringComparer]::Ordinal.Compare($previous, $name) -ge 0) { throw 'Manifest entries must be strictly ordered.' }
        if (($row.bytes -isnot [long] -and $row.bytes -isnot [int]) -or $row.bytes -lt 0) {
            throw 'Invalid manifest entry byte count.'
        }
        if ($row.sha256 -isnot [string] -or $row.sha256 -cnotmatch '\A[A-F0-9]{64}\z') {
            throw 'Invalid manifest entry hash.'
        }
        $index.Add($name,$row)
        $previous = $name
    }
    return $index
}

function Compare-ManifestInventory {
    param([object[]]$Reference, [object[]]$Current, [switch]$IncludePaths)
    $left = Get-ManifestIndex $Reference
    $right = Get-ManifestIndex $Current
    $added = [Collections.Generic.List[string]]::new()
    $changed = [Collections.Generic.List[string]]::new()
    $removed = [Collections.Generic.List[string]]::new()
    foreach ($row in $Reference) {
        $path = $row.path
        if (-not $right.ContainsKey($path)) { $removed.Add($path) }
        elseif ($row.bytes -ne $right[$path].bytes -or $row.sha256 -cne $right[$path].sha256) { $changed.Add($path) }
    }
    foreach ($row in $Current) {
        if (-not $left.ContainsKey($row.path)) { $added.Add($row.path) }
    }
    $delta = [ordered]@{
        same = ($added.Count + $changed.Count + $removed.Count -eq 0)
        addedCount = $added.Count
        removedCount = $removed.Count
        changedCount = $changed.Count
    }
    if ($IncludePaths) {
        $delta.added = $added.ToArray()
        $delta.removed = $removed.ToArray()
        $delta.changed = $changed.ToArray()
    }
    [pscustomobject]$delta
}

# Project source or ZIP inventory onto the same canonical portable names.
# This digest is independent of compression metadata, unlike the ZIP hash.
function Get-PortableContentDigest {
    param([object[]]$Files, [switch]$FromSource)
    $map = Get-LauncherPackageMap
    $index = [Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    foreach ($file in $Files) {
        if ($index.ContainsKey($file.path)) { throw 'Duplicate payload inventory path.' }
        $index.Add($file.path,$file)
    }
    if (-not $FromSource -and $index.Count -ne $map.Count) { throw 'Incorrect portable inventory count.' }
    $portable = @(foreach ($name in $map.psbase.Keys) {
        $key = if ($FromSource) { $map[$name] } else { $name }
        if (-not $index.ContainsKey($key)) { throw "Missing portable inventory entry: $name" }
        $row = $index[$key]
        if ($row.sha256 -isnot [string] -or $row.sha256 -cnotmatch '\A[0-9a-fA-F]{64}\z') { throw 'Invalid portable content hash.' }
        [pscustomobject]@{ path=$name; bytes=$row.bytes; sha256=$row.sha256.ToUpperInvariant() }
    })
    $null = Get-ManifestIndex $portable
    return Get-ManifestContentDigest $portable
}
