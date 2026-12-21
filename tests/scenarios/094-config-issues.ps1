# Classify file, parsing and field problems in offline status

$path = Join-Path $temp 'private-fixture.json'
function Assert-ConfigIssue([string]$Context) {
    $r = Get-LauncherConfigCheck -Path $path -Required
    Equal $r.errorContext $Context
    Equal $r.errorCode 'configuration_invalid'
    Equal $r.valid $false
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Identify a directory supplied instead of a JSON profile' {
    $path = $temp
    Assert-ConfigIssue 'not_a_file'
}
