[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$ShortcutDirectory = '',
    [string]$AppPath = '',
    [string]$ConfigPath = '',
    [switch]$AsJson,
    [switch]$ReplaceExisting
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Launcher not found: $launcher" }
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
} elseif (-not $WhatIfPreference) {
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
    backupPath = $null
    verified = $false
}

if ($WhatIfPreference -and $AsJson) {
    $result.action = if ($exists) { 'would_replace' } else { 'would_create' }
    if ($exists) { $result.backupPath = Get-UniqueBackupPath -TargetPath $shortcut }
} elseif ($PSCmdlet.ShouldProcess($shortcut, 'Create dynamic-proxy Antigravity shortcut')) {
    $wsh = New-Object -ComObject WScript.Shell
    $directory = [IO.Path]::GetDirectoryName($shortcut)
    $stage = [IO.Path]::Combine($directory, ('.launcher-' + [guid]::NewGuid().ToString('N') + '.lnk'))
    if (Test-Path -LiteralPath $stage) { throw 'Temporary shortcut name is occupied.' }
    try {
        # Build a fresh link so replacement never inherits the old link's
        # working directory, hotkey, launch flags or arguments.
        $s = $wsh.CreateShortcut($stage)
        $s.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $s.Arguments = Get-AutoShortcutArguments -Launcher $launcher -AppPath $shortcutApp -ConfigPath $shortcutProfile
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
    $result.action = if ($exists) { 'replaced' } else { 'created' }
    if (-not $AsJson) {
        Write-Host "[+] Created: $shortcut"
        Write-Host '[!] Fully quit Antigravity before using this shortcut; it will not force-close an existing instance.'
    }
}
if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 }
