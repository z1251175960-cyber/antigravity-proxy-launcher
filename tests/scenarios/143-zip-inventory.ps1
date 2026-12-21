# Validate the portable ZIP directory without extraction

. (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
function Entries {
    foreach ($key in (Get-LauncherPackageMap).psbase.Keys) {
        [pscustomobject]@{ FullName=$key; Length=19; ExternalAttributes=0 }
    }
}

Scenario 'Index the exact runtime entries independently of central directory order' {
    $items = @(Entries)
    [array]::Reverse($items)
    $index = Get-LauncherArchiveIndex $items
    Equal $index.Count 12
    Equal $index['scripts/diagnose.ps1'].FullName 'scripts/diagnose.ps1'
}

Scenario 'Reject an archive missing just one dependency or all entries' {
    Reject { Get-LauncherArchiveIndex @(Entries | Select-Object -Skip 1) } 'Incomplete'
    Reject { Get-LauncherArchiveIndex @() } 'Incomplete'
}

Scenario 'Reject repeated names even when individual metadata agrees' {
    $items = @(Entries)
    Reject { Get-LauncherArchiveIndex ($items + $items[2]) } 'Duplicate'
}

Scenario 'Reject unexpected private settings and source-only scripts' {
    foreach ($name in @('launcher.local.json', 'scripts/install.ps1', 'private-fixture')) {
        $items = @(Entries)
        $items[0].FullName = $name
        Reject { Get-LauncherArchiveIndex $items } 'Unexpected'
    }
}

Scenario 'Require the original case and canonical entry separator' {
    foreach ($name in @('scripts/DIAGNOSE.PS1', 'scripts\diagnose.ps1', './VERSION')) {
        $items = @(Entries)
        $items[0].FullName = $name
        Reject { Get-LauncherArchiveIndex $items } 'Unexpected'
    }
}

Scenario 'Exclude directory entries as well as non-relative ZIP paths' {
    foreach ($name in @('scripts/', '/LICENSE', 'D:/VERSION', '../README.md')) {
        $items = @(Entries)
        $items[0].FullName = $name
        Reject { Get-LauncherArchiveIndex $items } 'Unexpected'
    }
}

Scenario 'Reject non-regular Unix file types and Windows directory or reparse attributes' {
    foreach ($attr in 0x10,0x400,0xa0000000,0x40000000) {
        $items = @(Entries)
        $items[0].ExternalAttributes = $attr
        Reject { Get-LauncherArchiveIndex $items } 'Non-regular'
    }
}

Scenario 'Check individual uncompressed byte limits before opening any member' {
    foreach ($size in -1,0,2097153) {
        $items = @(Entries)
        $items[2].Length = $size
        Reject { Get-LauncherArchiveIndex $items } 'entry size'
    }
}

Scenario 'Bound the sum even when each declared entry fits its own limit' {
    $items = @(Entries)
    foreach ($item in $items) { $item.Length = 1MB }
    Reject { Get-LauncherArchiveIndex $items } 'payload exceeds'
}

Scenario 'Read the real package directory without extracting or executing any member' {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $p = Join-Path $temp 'inventory.zip'
    $null = & (Join-Path $root 'scripts\New-LauncherPackage.ps1') -OutputPath $p
    $z = [IO.Compression.ZipFile]::OpenRead($p)
    try {
        $index = Get-LauncherArchiveIndex $z.Entries
        Equal $index.Count $z.Entries.Count
        Check ($index['VERSION'].Length -gt 0)
    } finally { $z.Dispose() }
    Equal ([IO.Directory]::GetFiles($temp)).Count 1
}
