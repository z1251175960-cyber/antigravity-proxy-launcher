# Create independent Windows shortcuts for selected profiles

$install = Join-Path $root 'scripts\install-auto.ps1'
$inspect = Join-Path $root 'scripts\Get-ShortcutMetadata.ps1'
$remove = Join-Path $root 'scripts\uninstall-auto.ps1'
$exe = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($exe,'inert file for shortcut icon only')
$file = Join-Path $temp 'private-fixture profile [1].json'
[IO.File]::WriteAllText($file,(@{AppPath=$exe;Proxy='127.0.0.1:43210'} | ConvertTo-Json -Compress))
function Profile-Shortcut([string]$Leaf,[hashtable]$Extra=@{}) {
    & $install -ShortcutDirectory $temp -ShortcutName $Leaf -ConfigPath $file -AsJson @Extra | ConvertFrom-Json
}
function Read-Shortcut([string]$Leaf) {
    (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $temp $Leaf))
}

Scenario 'Create a verified profile-aware shortcut without embedding its endpoint or pinning its app' {
    $r = Profile-Shortcut 'team.lnk'
    Equal $r.action 'created'
    Equal $r.verified $true
    Equal $r.configPathPinned $true
    Equal $r.appPathPinned $false
    $line = (Read-Shortcut 'team.lnk').Arguments
    Check ($line -notmatch '43210|-Proxy Auto')
    Equal @(Split-WindowsArgumentText $line | Select-Object -Last 2) @('-ConfigPath',$file)
}

Scenario 'Preview the file-backed shortcut without writing it or checking application existence' {
    $r = Profile-Shortcut 'plan.lnk' @{WhatIf=$true}
    Equal $r.action 'would_create'
    Equal $r.appChecked $false
    Equal $r.configPathPinned $true
    Check (-not [IO.File]::Exists($r.shortcutPath))
}

Scenario 'Expose profile pin presence in metadata without revealing the command' {
    $null = Profile-Shortcut 'meta.lnk'
    $json = & $inspect -ShortcutDirectory $temp -ShortcutName 'meta.lnk' -AsJson
    Check ($json -notmatch 'private-fixture|43210')
    $r = $json | ConvertFrom-Json
    Equal $r.ownedByProject $true
    Equal $r.configPathPinned $true
    Equal $r.appPathPinned $false
}

Scenario 'Pin both file and application only when the application override is explicit' {
    $r = Profile-Shortcut 'both.lnk' @{AppPath=$exe}
    Equal $r.appPathPinned $true
    Equal $r.configPathPinned $true
    $line = (Read-Shortcut 'both.lnk').Arguments
    Equal @(Split-WindowsArgumentText $line | Select-Object -Last 4) @('-ConfigPath',$file,'-AppPath',$exe)
}

Scenario 'Reject an explicit absent profile even for a dry run' {
    $missing = Join-Path $temp 'private-fixture-missing.json'
    Reject { & $install -ShortcutDirectory $temp -ShortcutName 'absent.lnk' -ConfigPath $missing -WhatIf -AsJson } 'configuration not found'
    Check (-not [IO.File]::Exists((Join-Path $temp 'absent.lnk')))
}

Scenario 'Reject an invalid profile even if an explicit app path would otherwise be usable' {
    $bad = Join-Path $temp 'invalid.json'
    [IO.File]::WriteAllText($bad,'{"private-fixture":true}')
    Reject { & $install -ShortcutDirectory $temp -ShortcutName 'invalid.lnk' -AppPath $exe -ConfigPath $bad } 'Unknown launcher'
    Check (-not [IO.File]::Exists((Join-Path $temp 'invalid.lnk')))
}

Scenario 'Preserve the original auto mode and its command-line proxy selection' {
    $r = & $install -ShortcutDirectory $temp -ShortcutName 'auto.lnk' -AppPath $exe -AsJson | ConvertFrom-Json
    Equal $r.configPathPinned $false
    Check ((Read-Shortcut 'auto.lnk').Arguments -match '-Proxy Auto')
}

Scenario 'Archive a profile shortcut even after the profile file has disappeared' {
    $source = Join-Path $temp 'later.json'
    [IO.File]::Copy($file,$source)
    $null = & $install -ShortcutName 'later.lnk' -ShortcutDirectory $temp -ConfigPath $source -AsJson
    [IO.File]::Move($source,($source+'.renamed'))
    $r = & $remove -ShortcutName 'later.lnk' -ShortcutDirectory $temp -Archive -AsJson | ConvertFrom-Json
    Equal $r.action 'archived'
    Check ([IO.File]::Exists($r.archivePath))
}

Scenario 'Keep the prior auto link as a byte-identical backup during migration' {
    $old = & $install -ShortcutDirectory $temp -ShortcutName 'replace.lnk' -AppPath $exe -AsJson | ConvertFrom-Json
    $oldHash = (Get-FileHash -LiteralPath $old.shortcutPath).Hash
    $r = Profile-Shortcut 'replace.lnk' @{ReplaceExisting=$true}
    Equal $r.action 'replaced'
    Equal (Get-FileHash -LiteralPath $r.backupPath).Hash $oldHash
    Equal $r.configPathPinned $true
}

Scenario 'Keep a profile path stable across changes to the current shell directory' {
    Push-Location -LiteralPath $temp
    try {
        $r = & $install -ShortcutDirectory $temp -ShortcutName 'relative.lnk' -ConfigPath ([IO.Path]::GetFileName($file)) -AsJson | ConvertFrom-Json
    } finally { Pop-Location }
    Equal $r.verified $true
    Equal (@(Split-WindowsArgumentText (Read-Shortcut 'relative.lnk').Arguments)[-1]) $file
}
