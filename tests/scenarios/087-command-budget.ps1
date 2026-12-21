# Validate the full Windows command line before starting the process

function Get-ProcessNoProxyValue { 'localhost,127.0.0.1,::1' }
$app = 'C:\Apps With Spaces\Antigravity.exe'
$base = @{AppPath=$app; ProxyUrl='http://127.0.0.1:7890'}
$room = 32767 - $app.Length - 4

Scenario 'Measure the command line even when there are no arguments' {
    Equal (Get-LauncherCommandLength $app '') ($app.Length + 3)
    Equal (Get-LauncherCommandLength $app '--a') ($app.Length + 7)
}

Scenario 'Reject too many UTF-16 units even when the argument count is small' {
    $raw = 'private-fixture' + ('a' * $room)
    Reject { New-AntigravityStartInfo @base -Arguments $raw } 'Arguments must fit'
}

Scenario 'Permit the exact command line budget and reject the next character' {
    $raw = 'a' * $room
    Equal (New-AntigravityStartInfo @base -Arguments $raw).Arguments.Length $room
    Reject { New-AntigravityStartInfo @base -Arguments ($raw + 'a') } 'Arguments must fit'
}

Scenario 'Include both Chromium switches in the final process budget' {
    Reject { New-AntigravityStartInfo @base -Arguments ('a' * $room) -UseChromiumProxy } 'Arguments must fit'
    $short = New-AntigravityStartInfo @base -UseChromiumProxy
    Check ((Get-LauncherCommandLength $app $short.Arguments) -gt (Get-LauncherCommandLength $app ''))
}

Scenario 'Measure supplementary characters as two UTF-16 units' {
    $emoji = [char]::ConvertFromUtf32(0x1f4ce)
    Equal (Get-LauncherCommandLength $app $emoji) ($app.Length + 6)
    Reject { New-AntigravityStartInfo @base -Arguments (('a' * ($room-1)) + $emoji) } 'Arguments must fit'
}

Scenario 'Account for argument quoting and escaped trailing slashes' {
    $data = ('a' * ($room - 3)) + ' \'
    Reject { New-AntigravityStartInfo @base -ArgumentList @($data) } 'Arguments must fit'
    $rendered = Join-WindowsCommandLineArguments @($data)
    Equal $rendered.Length ($data.Length + 3)
}

Scenario 'Reject embedded NULs before constructing the child environment' {
    Reject { New-AntigravityStartInfo @base -ArgumentList @('private-fixture'+[char]0+'tail') } 'Arguments must not contain NUL'
    Reject { New-AntigravityStartInfo @base -Arguments ("a" + [char]0 + "b") } 'Arguments must not contain NUL'
}

Scenario 'Classify the overlength rejection as an argument error' {
    $message = $null
    try { $null = New-AntigravityStartInfo @base -Arguments ('x' * 32767) } catch { $message = $_.Exception.Message }
    Equal (Get-LauncherErrorCode $message) 'arguments_invalid'
}

Scenario 'Count separators for an array of intentionally empty arguments' {
    $info = New-AntigravityStartInfo @base -ArgumentList @('', '', '')
    Equal $info.Arguments.Length 8
    Equal (Get-LauncherCommandLength $app $info.Arguments) ($app.Length + 12)
}

Scenario 'Reject a raw argument tail before tokenizing an oversized input' {
    function Split-WindowsArgumentText { throw 'unexpected parse' }
    Reject { New-AntigravityStartInfo @base -Arguments ('z' * 32768) -UseChromiumProxy } 'Arguments must fit'
}
