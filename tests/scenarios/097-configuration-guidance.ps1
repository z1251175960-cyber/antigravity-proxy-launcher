# Explain how to correct invalid profiles

$file = Join-Path $temp 'guide.json'
function Assert-Guide([string]$Expected,[string]$Phrase) {
    $r = Get-LauncherConfigCheck -Path $file -Required
    Equal $r.errorContext $Expected
    Check ($r.hint.Contains($Phrase))
    Check ($r.hint -notmatch 'private-fixture')
    Equal (Get-LauncherConfigCheck -Path '').hint $null
}

Scenario 'Recommend a real file rather than a folder or missing path' {
    $file = $temp
    Assert-Guide 'not_a_file' 'directory'
    Check ((Get-LauncherConfigurationHint 'missing_configuration') -ne (Get-LauncherConfigurationHint other))
}
