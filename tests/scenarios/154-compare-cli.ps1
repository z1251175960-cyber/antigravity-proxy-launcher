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

Scenario 'Keep the compact summary free of input paths and show changed field names' {
    $line = & $tool -ConfigOnly -ConfigPath $a -CompareConfigPath $b -Compact
    Equal $line 'valid=True; sameSettings=False; changed=SkipWindowCheck,UseChromiumProxy; side=; context='
}

Scenario 'Refuse an accidental runtime request instead of starting discovery' {
    Reject { & $tool -CompareConfigPath $b } 'requires -ConfigOnly'
}

Scenario 'Prevent a network override from being silently ignored during a file comparison' {
    Reject { & $tool -ConfigOnly -NoConfig -CompareConfigPath $b -Proxy 'private-fixture' } 'without -Proxy'
}

Scenario 'Keep an explicit missing comparison distinct from a missing optional base' {
    $absent = Join-Path $temp 'private-fixture-missing'
    $raw = & $tool -ConfigOnly -NoConfig -CompareConfigPath $absent -AsJson
    Check ($raw -notmatch 'private-fixture')
    $r = $raw | ConvertFrom-Json
    Equal $r.errorSide 'comparison'
    Equal $r.errorContext 'missing_configuration'
    Equal $r.sameSettings $null
}

Scenario 'Keep an explicit missing baseline distinct from built-in defaults' {
    $absent = Join-Path $temp 'private-fixture-no-base'
    $r = & $tool -ConfigOnly -ConfigPath $absent -CompareConfigPath $b -AsJson | ConvertFrom-Json
    Equal $r.errorSide 'base'
    Equal $r.source 'unavailable'
    Equal $r.changedFields @()
}

Scenario 'Do not turn an explicitly empty comparison path into a one-file check' {
    $r = & $tool -ConfigOnly -NoConfig -CompareConfigPath '' -AsJson | ConvertFrom-Json
    Equal $r.valid $false
    Equal $r.errorSide 'comparison'
    Equal $r.resultType 'configuration_comparison'
}

Scenario 'Confirm shareable comparison reveals no private settings or paths' {
    $f = Join-Path $temp 'private-fixture.json'
    [IO.File]::WriteAllText($f,'{"ArgumentList":["private-fixture"],"Proxy":"127.0.0.1:54321"}')
    $raw = & $tool -ConfigOnly -NoConfig -CompareConfigPath $f -Shareable
    Check ($raw -notmatch 'private-fixture|54321|127\.0\.0\.1')
    Equal ($raw | ConvertFrom-Json).changedFields @('Proxy','ArgumentList')
}

Scenario 'Compare identical files even when process, listener and registry commands are unavailable' {
    function Get-Process { throw 'no process inspection' }
    function Get-NetTCPConnection { throw 'no listener inspection' }
    function Get-ItemProperty { throw 'no registry inspection' }
    $r = & $tool -ConfigOnly -ConfigPath $a -CompareConfigPath $a -AsJson | ConvertFrom-Json
    Equal $r.sameSettings $true
    Equal $r.changedFields @()
}
