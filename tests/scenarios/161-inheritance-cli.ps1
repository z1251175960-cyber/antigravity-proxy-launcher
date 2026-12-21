# Control bypass inheritance in both runtime commands

$startTool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$statusTool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$base = @{ AppPath='D:\Apps\Antigravity.exe';ProxyUrl='http://127.0.0.1:4100' }
function Get-WindowsProxyBypassValue { 'windows.test' }
function Get-InheritedNoProxyValue { 'parent.test' }

Scenario 'Keep both NO_PROXY name variants isolated in a new process environment' {
    $psi = New-AntigravityStartInfo @base -NoProxySource None
    $value = $psi.EnvironmentVariables['NO_PROXY']
    Equal $value $psi.EnvironmentVariables['no_proxy']
    Check ($value -notmatch 'parent\.test|windows\.test')
    Equal @($value -split ',').Count 3
}

Scenario 'Honor the process-only choice in actual start info' {
    $psi = New-AntigravityStartInfo @base -NoProxySource Process
    $value = $psi.EnvironmentVariables['NO_PROXY']
    Check ($value -match 'parent\.test' -and $value -notmatch 'windows\.test')
}

Scenario 'Honor Windows-only inheritance without canceling explicit additions' {
    $psi = New-AntigravityStartInfo @base -NoProxySource Windows -AdditionalNoProxy 'extra.test'
    $value = $psi.EnvironmentVariables['NO_PROXY']
    Check ($value -match 'windows\.test' -and $value -match 'extra\.test' -and $value -notmatch 'parent\.test')
}

Scenario 'Keep explicit Chromium settings independent of environment inheritance' {
    $s = New-AntigravityStartInfo @base -NoProxySource None -UseChromiumProxy -ChromiumBypassList 'office.test'
    Check ($s.Arguments -match '--proxy-bypass-list=office\.test')
    Check ($s.EnvironmentVariables['NO_PROXY'] -notmatch 'office\.test')
    Equal $s.EnvironmentVariables['HTTP_PROXY'] $base.ProxyUrl
}

Scenario 'Expose the inheritance choice in a no-network launch preview' {
    $r = & $startTool -PlanOnly -NoConfig -NoProxySource Windows -AsJson | ConvertFrom-Json
    Equal $r.noProxySource 'Windows'
    Equal $r.networkChecked $false
}

Scenario 'Report the resulting rule counts during runtime status inspection' {
    $r = & $statusTool -NoConfig -NoProxySource None -Proxy 'invalid' -AdditionalNoProxy 'extra.test' -SkipAppCheck -AsJson | ConvertFrom-Json
    Equal $r.noProxySummary.source 'None'
    Equal $r.noProxyTokenCount 4
    Equal $r.noProxySummary.windowsCount 0
    Equal $r.noProxySummary.inheritedCount 0
}

Scenario 'Share only the inheritance policy and fit indicator without revealing bypass values' {
    $json = & $statusTool -NoConfig -NoProxySource None -AdditionalNoProxy 'private-fixture.test' -SkipAppCheck -Proxy 'invalid' -Shareable
    Check ($json -notmatch 'private-fixture')
    $r = $json | ConvertFrom-Json
    Equal $r.noProxySource 'None'
    Equal $r.noProxyWithinLimit $true
}

Scenario 'Keep runtime inheritance overrides out of file-only inspection' {
    Reject { & $statusTool -ConfigOnly -NoConfig -NoProxySource Process } 'without -NoProxySource'
}

Scenario 'Carry the source choice through a genuine loopback validation result' {
    $server = Start-LoopbackFixture
    try {
        $r = & $startTool -ValidateOnly -NoConfig -NoProxySource None -Proxy $server.Candidate.Uri.AbsoluteUri -AllowRemoteProxy -AsJson | ConvertFrom-Json
        Equal $r.noProxySource 'None'
        Equal $r.validateOnly $true
        Equal $server.Requests.Count 1
    } finally { Stop-LoopbackFixture $server }
}

Scenario 'Verify the isolated environment in an actual short-lived child, not only the start info' {
    $exe = if ($PSVersionTable.PSEdition -eq 'Core') { Join-Path $PSHOME 'pwsh.exe' } else { Join-Path $PSHOME 'powershell.exe' }
    $file = Join-Path $temp 'child-env.txt'
    $arg = "[IO.File]::WriteAllText('" + $file.Replace("'","''") + "',[Environment]::GetEnvironmentVariable('NO_PROXY'))"
    $items = @('-NoLogo','-NoProfile','-NonInteractive','-Command',$arg)
    $before = [Environment]::GetEnvironmentVariable('NO_PROXY','Process')
    $child = Start-AntigravityWithProxy -AppPath $exe -ProxyUrl $base.ProxyUrl -ArgumentList $items -NoProxySource None -AdditionalNoProxy 'fixture.test'
    try {
        Check ($child.WaitForExit(15000))
        Equal $child.ExitCode 0
        Equal ([IO.File]::ReadAllText($file)) (Get-ProcessNoProxyValue -NoProxySource None -AdditionalNoProxy 'fixture.test')
        Equal ([Environment]::GetEnvironmentVariable('NO_PROXY','Process')) $before
    } finally { $child.Dispose() }
}
