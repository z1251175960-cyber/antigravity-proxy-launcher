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
