# Explain the effective launch settings after command-line overrides

$p = Join-Path $temp 'config.json'
$tool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
function Review-Plan([string]$FileText, [hashtable]$Overrides=@{}) {
    [IO.File]::WriteAllText($p,$FileText)
    $outcome = & $tool -PlanOnly -AsJson -ConfigPath $p @Overrides
    Check ($outcome -notmatch 'private-fixture')
    $outcome | ConvertFrom-Json
}

Scenario 'Keep file-only and resolved warnings aligned when no override is supplied' {
    $r = Review-Plan '{"Arguments":"--no-proxy-server --proxy-auto-detect","AllowRemoteProxy":true}'
    $fileCheck = Get-LauncherConfigCheck $p
    Equal $r.warningCodes $fileCheck.warningCodes
    Equal @($r.warningDetails | ForEach-Object { $_.hint }) @($fileCheck.warningDetails | ForEach-Object { $_.hint })
    Equal $r.configSource 'file'
}
