# Fix meaningful whitespace loss and share the process argument renderer

$base = @{AppPath='C:\Program Files\[tools]\Antigravity.exe'; ProxyUrl='http://localhost:3128'}
function Get-ProcessNoProxyValue { 'localhost' }

Scenario 'Preserve Unicode whitespace that is not a Windows argument separator' {
    $value = [string][char]0x00a0 + 'document' + [char]0x2003
    $p = New-LauncherCommandPlan @base -Arguments $value
    Equal $p.tail $value
    Equal @(Split-WindowsArgumentText $p.tail) @($value)
}

Scenario 'Preserve trailing spaces inside the final unterminated quoted token' {
    $p = New-LauncherCommandPlan @base -Arguments '"keep this   ' -UseChromiumProxy
    $tokens = @(Split-WindowsArgumentText $p.tail)
    Equal $tokens[-1] 'keep this   '
    Equal $tokens.Count 3
}

Scenario 'Retain the original raw tail after adding both proxy options' {
    $raw = "`t`t--name=x   "
    $p = New-LauncherCommandPlan @base -Arguments $raw -UseChromiumProxy
    Check ($p.tail.EndsWith($raw,[StringComparison]::Ordinal))
    Equal $p.options.mode 'raw'
    Equal $p.complete $true
}

Scenario 'Keep switch insertion before an explicit end-of-options marker' {
    $p = New-LauncherCommandPlan @base -ArgumentList @('--','--proxy-server=x') -UseChromiumProxy
    $argsOut = @(Split-WindowsArgumentText $p.tail)
    Equal $argsOut[1] '--proxy-server=http://localhost:3128'
    Equal $argsOut[2] '--'
    Equal $argsOut[3] '--proxy-server=x'
}

Scenario 'Distinguish a partial preview from a fully determined command length' {
    Equal (New-LauncherCommandPlan -AppPath $base.AppPath -UseChromiumProxy).complete $false
    Equal (New-LauncherCommandPlan -AppPath $base.AppPath).complete $true
    Equal (New-LauncherCommandPlan -ProxyUrl $base.ProxyUrl).complete $false
}

Scenario 'An explicit Chromium server switch can make the tail independent of discovery' {
    $p = New-LauncherCommandPlan -AppPath $base.AppPath -UseChromiumProxy -Arguments '--proxy-server=x'
    Equal $p.complete $true
    Equal $p.options.injectServer $false
    Equal $p.minimumUnits (Get-LauncherCommandLength $base.AppPath $p.tail)
}

Scenario 'Stop oversized list payloads before attempting Windows quoting' {
    function Join-WindowsCommandLineArguments { throw 'unexpected renderer' }
    Reject { New-LauncherCommandPlan @base -ArgumentList @(('a'*18000), ('b'*18000)) } 'Arguments must fit'
}

Scenario 'Reject excessive argument counts without allocating a rendered command' {
    function Get-LauncherArgumentPlan { throw 'unexpected preview' }
    Reject { New-LauncherCommandPlan @base -ArgumentList (@('')*16385) } 'Arguments must fit'
}

Scenario 'Keep literal bracket characters in the process working directory' {
    $psi = New-AntigravityStartInfo @base
    Equal $psi.WorkingDirectory 'C:\Program Files\[tools]'
    Equal $psi.Arguments ''
}

Scenario 'Use the same rendered bytes and quoting in launch preparation and preview' {
    $items = @('','text"quoted','space and slash\','--','a')
    $p = New-LauncherCommandPlan @base -ArgumentList $items -UseChromiumProxy
    $psi = New-AntigravityStartInfo @base -ArgumentList $items -UseChromiumProxy
    Equal $psi.Arguments $p.tail
    Equal $p.minimumUnits (Get-LauncherCommandLength $psi.FileName $psi.Arguments)
    Equal @(Split-WindowsArgumentText $psi.Arguments | Select-Object -Skip 2) $items
}
