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
