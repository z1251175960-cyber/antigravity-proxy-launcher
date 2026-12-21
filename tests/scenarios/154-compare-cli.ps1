# Add offline profile comparison to the status command

$tool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$a = Join-Path $temp 'private-fixture [base].json'
$b = Join-Path $temp 'private-fixture [other].json'
[IO.File]::WriteAllText($a,'{"SkipWindowCheck":true}')
[IO.File]::WriteAllText($b,'{"UseChromiumProxy":false}')

Scenario 'Expose the two-profile comparison separately from status and health' {
    $r = & $tool -ConfigOnly -ConfigPath $a -CompareConfigPath $b -AsJson | ConvertFrom-Json
    Equal $r.resultType 'configuration_comparison'
    Equal $r.changedFields @('SkipWindowCheck','UseChromiumProxy')
    Equal $r.onlySuppliedInBase @('SkipWindowCheck')
    Equal $r.onlySuppliedInComparison @('UseChromiumProxy')
    Check (-not $r.PSObject.Properties['healthy'])
}

Scenario 'Compare a profile to built-in defaults with no implicit local settings' {
    $r = & $tool -NoConfig -ConfigOnly -CompareConfigPath $b -AsJson | ConvertFrom-Json
    Equal $r.source 'defaults'
    Equal $r.changedFields @('UseChromiumProxy')
    Equal $r.valid $true
}
