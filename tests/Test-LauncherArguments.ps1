[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')

foreach ($sample in '[]', '[ ]', "[`t`r`n]") {
    Assert (@(ConvertFrom-LauncherArgumentsJson -Json $sample).Count -eq 0) 'empty array must stay empty'
}
foreach ($value in '--single', '', '2026-12-20T01:02:03Z', '1', 'true') {
    $items = @(ConvertFrom-LauncherArgumentsJson -Json ('["' + $value + '"]'))
    Assert ($items.Count -eq 1 -and $items[0] -is [string] -and $items[0] -ceq $value) 'singleton string must be exact'
}
foreach ($sample in '', ' ', '"single"', 'true', '1', 'null', '[null]', '[false]', '[1]', '[{}]',
    '[["nested","array"]]', '["x",[]]', '["nul\u0000suffix"]', '["private-sample-unterminated]') {
    $errorText = ''
    try { $null = ConvertFrom-LauncherArgumentsJson -Json $sample } catch { $errorText = $_.Exception.Message }
    Assert ($errorText -like 'ArgumentsJson*' -and $errorText -notmatch 'private-sample') 'invalid arguments must fail without echoing the supplied JSON'
}
$info = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://127.0.0.1:3128' -ArgumentList $null
Assert ($info.Arguments -ceq '') 'null argument list must not throw in strict mode'

function Invoke-LauncherChild([hashtable]$Options, [string[]]$Expected) {
    # The temporary executable is unrelated to a user's running application.
    # Isolate only the preflight name check, not discovery, launching or argv.
    function Get-Process {
        [CmdletBinding()] param([string]$Name)
        if ($Name -ne 'Antigravity') { throw 'Unexpected process query in launch test.' }
    }
    $lines = & $start -AppPath $app -Proxy $proxyUrl -SkipWindowCheck -AllowRemoteProxy -AsJson @Options
    $result = $lines | ConvertFrom-Json
    if ($result.resultType -ne 'launcher') { throw "Launch fixture failed: $($result.message)" }
    Assert (-not $result.validateOnly -and $result.pid -gt 0 -and $result.appPath -eq $app) 'must really start the test executable'
    [IO.File]::WriteAllText((Join-Path $temp "observed-$($result.pid)"), 'ok')
    $child = $null
    try {
        try { $child = [Diagnostics.Process]::GetProcessById($result.pid) } catch [ArgumentException] {}
        if ($child) { Assert ($child.WaitForExit(5000)) 'test executable must exit by itself' }
    } finally { if ($child) { $child.Dispose() } }
    $record = [IO.File]::ReadAllLines((Join-Path $temp 'child.txt'))
    Assert ([int]$record[0] -eq $result.pid -and $record[1] -ceq $proxyUrl -and $record[2] -ceq 'True') 'child PID, proxy and NO_PROXY'
    Assert ($record.Length -eq 3 + $Expected.Count) 'exact Windows argument count'
    for ($i = 0; $i -lt $Expected.Count; $i++) {
        $actual = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($record[$i + 3]))
        Assert ($actual -ceq $Expected[$i]) "Windows argument $i must round-trip"
    }
}

$temp = New-LauncherTestDirectory
$server = $null
$before = [Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process')
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
    $app = Join-Path $temp 'Antigravity.exe'
    $start = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    & $compiler /nologo /target:exe "/out:$app" (Join-Path $PSScriptRoot 'fixtures\LauncherProbe.cs')
    Assert ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $app)) 'build temporary child with the .NET Framework compiler'
    $server = Start-LoopbackFixture
    $proxyUrl = ConvertTo-ProxyEndpointDisplay $server.Candidate.Uri
    $defaults = @('--proxy-bypass-list=localhost;127.0.0.1;::1', "--proxy-server=$proxyUrl")
    Invoke-LauncherChild -Options @{ NoConfig = $true } -Expected $defaults
    $config = Join-Path $temp 'config.json'
    [IO.File]::WriteAllText($config, '{"Arguments":"--from-config"}')
    Invoke-LauncherChild -Options @{ ConfigPath = $config; ArgumentsJson = '[ ]'; NoChromiumProxy = $true } -Expected @()
    Invoke-LauncherChild -Options @{ ConfigPath = $config; ArgumentsJson = '[""]' } -Expected ($defaults + @(''))
    $unicode = (-join [char[]](0x6d4b, 0x8bd5, 0x03b2))
    $argv = @($unicode, 'space and quote " here', 'C:\Program Files\Test\', 'description --proxy-server=not-a-switch', '', '2026-12-20T01:02:03Z')
    $options = @{ NoConfig = $true; ArgumentsJson = (ConvertTo-Json -InputObject $argv -Compress); ChromiumBypassList = 'localhost;two words' }
    Invoke-LauncherChild -Options $options -Expected (@('--proxy-bypass-list=localhost;two words', "--proxy-server=$proxyUrl") + $argv)
    $flags = @('--proxy-bypass-list=already set', "--proxy-server=$proxyUrl")
    Invoke-LauncherChild -Options @{ NoConfig = $true; ArgumentsJson = (ConvertTo-Json -InputObject $flags -Compress) } -Expected $flags
    [IO.File]::WriteAllText($config, '{"ArgumentList":["--example","a b",""]}')
    Invoke-LauncherChild -Options @{ ConfigPath = $config } -Expected ($defaults + @('--example','a b',''))
    Invoke-LauncherChild -Options @{ ConfigPath = $config; Arguments = '--raw' } -Expected ($defaults + @('--raw'))
    Invoke-LauncherChild -Options @{ ConfigPath = $config; ArgumentsJson = '[]' } -Expected $defaults
    Assert ($server.Requests.Count -eq 8) 'exactly one protocol check for each child startup'
    $conflict = & $start -Arguments 'foo' -ArgumentsJson '[]' -NoConfig -ValidateOnly -AsJson | ConvertFrom-Json
    Assert ($conflict.resultType -eq 'error' -and $conflict.message -match 'not both') 'two explicit argument modes must conflict'
    Assert ([Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process') -ceq $before) 'launch must not change parent proxy'
} finally {
    if ($server) { Stop-LoopbackFixture $server }
    Remove-LauncherTestDirectory $temp
}
Write-Host 'Launcher argument and real child-process checks passed.'
