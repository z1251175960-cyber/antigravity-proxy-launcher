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
