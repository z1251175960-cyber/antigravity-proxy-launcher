# Verify a staged Windows shortcut before publishing it

$tool = Join-Path $root 'scripts\install-auto.ps1'
$path = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($path,'not an executable')
function Install-Fresh([string]$Leaf,[switch]$Replace) {
    & $tool -ShortcutName $Leaf -ShortcutDirectory $temp -ReplaceExisting:$Replace -AppPath $path -AsJson | ConvertFrom-Json
}
function Old-Link([string]$Leaf) {
    $filePath = Join-Path $temp $Leaf
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($filePath)
    $link.TargetPath = $path
    $link.Arguments = '--old'
    $link.Description = 'fixture'
    $link.Save()
    $filePath
}

Scenario 'Publish a new verified link with no leftover staging file' {
    $r = Install-Fresh new.lnk
    Equal $r.action 'created'
    Equal $r.verified $true
    Equal @([IO.Directory]::GetFiles($temp,'.launcher-*.lnk')) @()
}
