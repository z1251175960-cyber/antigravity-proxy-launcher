# Validate the full Windows command line before starting the process

function Get-ProcessNoProxyValue { 'localhost,127.0.0.1,::1' }
$app = 'C:\Apps With Spaces\Antigravity.exe'
$base = @{AppPath=$app; ProxyUrl='http://127.0.0.1:7890'}
$room = 32767 - $app.Length - 4

Scenario 'Measure the command line even when there are no arguments' {
    Equal (Get-LauncherCommandLength $app '') ($app.Length + 3)
    Equal (Get-LauncherCommandLength $app '--a') ($app.Length + 7)
}
