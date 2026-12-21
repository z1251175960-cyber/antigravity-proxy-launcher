# Read settings and their origin in one pass

$fixture = Join-Path $temp 'profile[1].json'
function Snapshot([string]$Text) {
    [IO.File]::WriteAllText($fixture,$Text)
    Read-LauncherConfig -AsSnapshot -Path $fixture -Required
}

Scenario 'Report an optional absent file without inventing supplied settings' {
    $s = Read-LauncherConfig -Path $fixture -AsSnapshot
    Equal $s.source 'defaults'
    Equal $s.suppliedFields @()
    Equal $s.config.Proxy 'Auto'
}

Scenario 'Keep the existing plain settings API free of wrapper fields' {
    $a = Read-LauncherConfig -Path ''
    Equal $a.StartupTimeoutSeconds 20
    Check (-not $a.PSObject.Properties['suppliedFields'])
    Equal (Read-LauncherConfig -Path '' -AsSnapshot).source 'defaults'
}

Scenario 'Distinguish an empty profile from a missing file without reading registry settings' {
    $s = Snapshot '{}'
    Equal $s.source 'file'
    Equal $s.suppliedFields @()
    Equal $s.config.SkipWindowCheck $false
}

Scenario 'Recognize an explicitly specified false that matches the default' {
    $s = Snapshot '{"AllowRemoteProxy":false}'
    Equal $s.suppliedFields @('AllowRemoteProxy')
    Equal $s.config.AllowRemoteProxy $false
}

Scenario 'Normalize field spelling and order independently of input property order' {
    $s = Snapshot '{"arguments":"a b","PROXY":"Auto","schemaversion":1}'
    Equal $s.suppliedFields @('SchemaVersion','Proxy','Arguments')
    Equal $s.config.Arguments 'a b'
}

Scenario 'Do not lose an intentionally empty argument array in a snapshot' {
    $s = Snapshot '{"ArgumentList":[]}'
    Equal $s.config.ArgumentList @()
    Equal $s.suppliedFields @('ArgumentList')
}

Scenario 'Never accept a directory or a missing required profile as defaults' {
    Reject { Read-LauncherConfig -Path $temp -AsSnapshot } 'must be a file'
    Reject { Read-LauncherConfig -Path (Join-Path $temp 'absent.json') -Required -AsSnapshot } 'not found'
}

Scenario 'Read hidden local profile files using literal paths' {
    [IO.File]::WriteAllText($fixture,'{"SkipWindowCheck":true}')
    $attrs = [IO.File]::GetAttributes($fixture)
    try {
        [IO.File]::SetAttributes($fixture,($attrs -bor [IO.FileAttributes]::Hidden))
        Equal (Read-LauncherConfig -Path $fixture -AsSnapshot).config.SkipWindowCheck $true
    } finally { [IO.File]::SetAttributes($fixture,$attrs) }
}

Scenario 'Read the file only once when returning values and provenance' {
    $calls = [Collections.Generic.List[string]]::new()
    function Read-BoundedTextFile([string]$Path) {
        $calls.Add($Path)
        if ($calls.Count -eq 1) { return '{"Arguments":"first"}' }
        return '{"Proxy":"Auto"}'
    }
    $s = Snapshot '{}'
    Equal $calls.Count 1
    Equal $s.suppliedFields @('Arguments')
    Equal $s.config.Arguments 'first'
}

Scenario 'Fail closed on unreadable optional settings without leaking the path' {
    function Get-Item { throw 'private-fixture access denied' }
    Reject { Read-LauncherConfig -Path $fixture -AsSnapshot } 'cannot inspect'
    Equal (Read-LauncherConfig -Path '' -AsSnapshot).source 'defaults'
}
