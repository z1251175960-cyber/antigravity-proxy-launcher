[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$ShortcutDirectory = '',
    [string]$AppPath = '',
    [string]$ConfigPath = '',
    [switch]$AsJson,
    [ValidateRange(0,1000)] [int]$RestoreBackupIndex,
    [string]$ExpectedBackupSha256,
    [switch]$ReplaceExisting
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Launcher not found: $launcher" }
function Read-OwnedBackupCommand {
    param($Backup,[string]$Launcher,$Shell)
    # WSH requires a .lnk extension. Inspect a bounded private copy, never
    # execute it, and reconstruct only the recognized launcher command.
    $probe = [IO.Path]::Combine([IO.Path]::GetTempPath(), ('launcher-inspect-' + [guid]::NewGuid().ToString('N') + '.lnk'))
    $source = [IO.File]::OpenRead($Backup.path)
    try {
        if ($source.Length -ne $Backup.bytes -or $source.Length -gt 1MB) { throw 'Backup changed before inspection.' }
        $sink = [IO.File]::Open($probe,'CreateNew','Write','None')
        try {
            try { $source.CopyTo($sink) } finally { $sink.Dispose() }
            if ((Get-FileHash -LiteralPath $probe).Hash -ine $Backup.sha256) { throw 'Backup changed before inspection.' }
            try {
                $link = $Shell.CreateShortcut($probe)
                $ownership = Get-AutoShortcutOwnership $link $Launcher
            } catch { throw 'Cannot inspect archived shortcut.' }
            if (-not $ownership.owned) { throw 'Refusing to restore an unrelated shortcut.' }
            return [pscustomobject]@{ ownership=$ownership; arguments=$link.Arguments }
        } finally { [IO.File]::Delete($probe) }
    } finally { $source.Dispose() }
}

$restore = $PSBoundParameters.ContainsKey('RestoreBackupIndex')
if ($restore -and ($ReplaceExisting -or $PSBoundParameters.ContainsKey('ConfigPath') -or $PSBoundParameters.ContainsKey('AppPath'))) {
    throw 'RestoreBackupIndex cannot be combined with replacement or new path settings.'
}
if ($PSBoundParameters.ContainsKey('ExpectedBackupSha256') -and
    (-not $restore -or $ExpectedBackupSha256 -cnotmatch '\A[a-fA-F0-9]{64}\z')) {
    throw 'ExpectedBackupSha256 requires a restore index and 64 hex digits.'
}
$resolvedAppPath = $null
$shortcutProfile = ''
$selectedProfile = $null
if ($PSBoundParameters.ContainsKey('ConfigPath')) {
    $selectedProfile = Get-LauncherProfileSnapshot -Path $ConfigPath -Required
    $shortcutProfile = $selectedProfile.sourcePath
    if (-not (Test-ShortcutProfileName $shortcutProfile)) { throw 'Shortcut profile must be a local absolute JSON path.' }
}
if ($AppPath) {
    $resolvedAppPath = Find-AntigravityPath -ExplicitPath $AppPath
} elseif (-not $restore -and -not $WhatIfPreference) {
    $config = if ($selectedProfile) { $selectedProfile.config }
        else { Read-LauncherConfig -Path (Join-Path $PSScriptRoot '..\launcher.local.json') }
    $resolvedAppPath = Find-AntigravityPath -ExplicitPath $config.AppPath
}
# Only pin a CLI override. Otherwise the launcher must re-read its config.
$shortcutApp = if ($AppPath) { $resolvedAppPath } else { '' }
$shortcut = Get-DesktopShortcutPath -ShortcutName $ShortcutName -ShortcutDirectory $ShortcutDirectory
$exists = [bool](Test-Path -LiteralPath $shortcut)
if ($exists -and -not (Test-Path -LiteralPath $shortcut -PathType Leaf)) {
    throw 'Shortcut destination must not be a directory.'
}
$backup = $null
if ($restore) {
    if ($exists) { throw 'Restore requires a free shortcut name.' }
    $backup = Get-ShortcutBackupRecord $shortcut $RestoreBackupIndex
    if ($backup.state -ne 'readable') { throw "Cannot restore backup: $($backup.state)." }
    if ($ExpectedBackupSha256 -and $backup.sha256 -ine $ExpectedBackupSha256) { throw 'Backup SHA-256 mismatch.' }
}
if ($exists -and -not $ReplaceExisting) {
    throw 'Shortcut already exists. Use -ReplaceExisting to back it up and replace it.'
}
$result = [ordered]@{
    resultSchemaVersion = 1
    resultType = 'shortcut_install'
    shortcutPath = $shortcut
    existedBefore = $exists
    appPathPinned = [bool]$shortcutApp
    configPathPinned = [bool]$shortcutProfile
    appChecked = [bool]$resolvedAppPath
    action = 'skipped'
    backupPath = if ($restore) { $backup.path } else { $null }
    restoredFromIndex = if ($restore) { $RestoreBackupIndex } else { $null }
    verified = $false
}

if ($WhatIfPreference -and $AsJson) {
    $result.action = if ($restore) { 'would_restore' } elseif ($exists) { 'would_replace' } else { 'would_create' }
    if ($exists) { $result.backupPath = Get-UniqueBackupPath -TargetPath $shortcut }
} elseif ($PSCmdlet.ShouldProcess($shortcut, 'Create dynamic-proxy Antigravity shortcut')) {
    $wsh = New-Object -ComObject WScript.Shell
    if ($restore) {
        $original = Read-OwnedBackupCommand $backup $launcher $wsh
        $result.appPathPinned = $original.ownership.appPathPinned
        $result.configPathPinned = $original.ownership.configPathPinned
    }
    $directory = [IO.Path]::GetDirectoryName($shortcut)
    $stage = [IO.Path]::Combine($directory, ('.launcher-' + [guid]::NewGuid().ToString('N') + '.lnk'))
    if (Test-Path -LiteralPath $stage) { throw 'Temporary shortcut name is occupied.' }
    try {
        # Build a fresh link so replacement never inherits the old link's
        # working directory, hotkey, launch flags or arguments.
        $s = $wsh.CreateShortcut($stage)
        $s.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $s.Arguments = if ($restore) { $original.arguments }
            else { Get-AutoShortcutArguments -Launcher $launcher -AppPath $shortcutApp -ConfigPath $shortcutProfile }
        $s.WorkingDirectory = Split-Path -Path $launcher -Parent
        if ($resolvedAppPath) { $s.IconLocation = "$resolvedAppPath,0" }
        $s.Description = 'Antigravity with a verified per-process local proxy'
        $s.Save()
        if (-not (Test-AutoShortcutOwnership ($wsh.CreateShortcut($stage)) $launcher)) {
            throw 'Staged shortcut verification failed.'
        }
        if ($exists) {
            $previous = Get-Item -LiteralPath $shortcut -Force -ErrorAction Stop
            if ($previous -isnot [IO.FileInfo] -or ($previous.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw 'Refusing to replace a non-regular shortcut.'
            }
            $backupPath = Get-UniqueBackupPath -TargetPath $shortcut
            [IO.File]::Copy($shortcut, $backupPath, $false)
            $result.backupPath = $backupPath
            if (-not $AsJson) { Write-Host "[i] Existing shortcut backed up to: $backupPath" }
            # Replace in the same directory. Do not fall back to deleting
            # an existing file if the filesystem cannot perform this step.
            [IO.File]::Replace($stage, $shortcut, [NullString]::Value)
        } else {
            [IO.File]::Move($stage, $shortcut)
        }
    } finally {
        if ([IO.File]::Exists($stage)) { [IO.File]::Delete($stage) }
    }
    $result.verified = Test-AutoShortcutOwnership -Shortcut ($wsh.CreateShortcut($shortcut)) -Launcher $launcher
    if (-not $result.verified) { throw 'Shortcut verification failed after saving.' }
    $result.action = if ($restore) { 'restored' } elseif ($exists) { 'replaced' } else { 'created' }
    if (-not $AsJson) {
        Write-Host "[+] Created: $shortcut"
        Write-Host '[!] Fully quit Antigravity before using this shortcut; it will not force-close an existing instance.'
    }
}
if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 }
