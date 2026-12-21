# Fix meaningful whitespace loss and share the process argument renderer

$base = @{AppPath='C:\Program Files\[tools]\Antigravity.exe'; ProxyUrl='http://localhost:3128'}
function Get-ProcessNoProxyValue { 'localhost' }

Scenario 'Preserve Unicode whitespace that is not a Windows argument separator' {
    $value = [string][char]0x00a0 + 'document' + [char]0x2003
    $p = New-LauncherCommandPlan @base -Arguments $value
    Equal $p.tail $value
    Equal @(Split-WindowsArgumentText $p.tail) @($value)
}
