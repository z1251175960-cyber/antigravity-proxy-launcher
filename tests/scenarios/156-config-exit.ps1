# Allow automation to fail on invalid settings, warnings or setting drift

$tool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$bad = Join-Path $temp 'bad.json'
$warn = Join-Path $temp 'warn.json'
$same = Join-Path $temp 'same.json'
[IO.File]::WriteAllText($bad,'{"private-fixture":true}')
[IO.File]::WriteAllText($warn,'{"Arguments":"--no-proxy-server"}')
[IO.File]::WriteAllText($same,'{"Proxy":"Auto"}')

Scenario 'Give a clean profile an explicit successful exit even after another script failed' {
    $r = & $tool -ConfigOnly -NoConfig -FailOn Invalid -AsJson
    Equal $LASTEXITCODE 0
    Equal ($r | ConvertFrom-Json).valid $true
}

Scenario 'Return invalid-input exit status without losing the JSON error context' {
    $json = & $tool -ConfigOnly -ConfigPath $bad -FailOn Invalid -AsJson
    Equal $LASTEXITCODE 2
    Equal ($json | ConvertFrom-Json).errorContext 'unknown_field'
    Check ($json -notmatch 'private-fixture')
}

Scenario 'Allow advisory results when only invalid input should fail a build' {
    $json = & $tool -ConfigOnly -ConfigPath $warn -FailOn Invalid -AsJson
    Equal $LASTEXITCODE 0
    Equal ($json | ConvertFrom-Json).warningCodes @('direct_mode_switch')
}

Scenario 'Elevate valid warnings to exit three only on explicit request' {
    $json = & $tool -ConfigOnly -ConfigPath $warn -FailOn Warning -Shareable
    Equal $LASTEXITCODE 3
    Equal ($json | ConvertFrom-Json).valid $true
}

Scenario 'Give input errors priority over warning and drift exits' {
    $null = & $tool -ConfigOnly -ConfigPath $bad -FailOn Warning -Compact
    Equal $LASTEXITCODE 2
    $null = & $tool -ConfigOnly -NoConfig -CompareConfigPath $bad -FailOn Change -Compact
    Equal $LASTEXITCODE 2
}

Scenario 'Use exit four only for a valid comparison with changed settings' {
    $json = & $tool -ConfigOnly -NoConfig -CompareConfigPath $warn -FailOn Change -AsJson
    Equal $LASTEXITCODE 4
    Equal ($json | ConvertFrom-Json).changedFields @('Arguments')
    $null = & $tool -ConfigOnly -NoConfig -CompareConfigPath $warn -FailOn Invalid -Compact
    Equal $LASTEXITCODE 0
}

Scenario 'Ignore explicit default presence for the comparison gate' {
    $json = & $tool -ConfigOnly -NoConfig -CompareConfigPath $same -FailOn Change -AsJson
    Equal $LASTEXITCODE 0
    Equal ($json | ConvertFrom-Json).onlySuppliedInComparison @('Proxy')
}

Scenario 'Do not use a configuration-only gate for runtime probes' {
    Reject { & $tool -FailOn Invalid } 'requires -ConfigOnly'
    Reject { & $tool -ConfigOnly -NoConfig -FailOn Change } 'requires -CompareConfigPath'
}

Scenario 'Refuse a warning policy on reports that compare fields instead of warnings' {
    Reject { & $tool -ConfigOnly -NoConfig -CompareConfigPath $warn -FailOn Warning } 'single profile'
}

Scenario 'Propagate invalid-profile status to a separate PowerShell process with parseable stdout' {
    $exe = if ($PSVersionTable.PSEdition -eq 'Core') { Join-Path $PSHOME 'pwsh.exe' } else { Join-Path $PSHOME 'powershell.exe' }
    $json = & $exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $tool -ConfigOnly -ConfigPath $bad -FailOn Invalid -AsJson
    Equal $LASTEXITCODE 2
    Equal (($json -join "`n") | ConvertFrom-Json).valid $false
}
