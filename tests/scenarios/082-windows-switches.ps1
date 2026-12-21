# Fix proxy switch detection in raw Windows argument strings

function Get-ProcessNoProxyValue { 'localhost,127.0.0.1,::1' }
function Inspect-Arguments([string]$Text, [string[]]$Tokens = @()) {
    $info = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://127.0.0.1:13890' -UseChromiumProxy -Arguments $Text -ArgumentList $Tokens
    $info.Arguments
}
$server = '--proxy-server=http://127.0.0.1:13890'
$bypass = '--proxy-bypass-list=localhost;127.0.0.1;::1'

Scenario 'Keep the proxy when a quoted description mentions a server switch' {
    $raw = '"note --proxy-server=inside"'
    Equal (Inspect-Arguments $raw) "$bypass $server $raw"
}

Scenario 'Keep the bypass rules when a quoted description resembles a bypass switch' {
    $raw = '--title="note --proxy-bypass-list=example"'
    Equal (Inspect-Arguments $raw) "$bypass $server $raw"
}

Scenario 'Recognize a quoted standalone proxy switch followed by its value' {
    $raw = '"--proxy-server" "custom"'
    Equal (Inspect-Arguments $raw) "$bypass $raw"
}

Scenario 'Recognize quoted bypass tokens without injecting a second copy' {
    $raw = '"--proxy-bypass-list" "localhost;app.test"'
    Equal (Inspect-Arguments $raw) "$server $raw"
}

Scenario 'Treat arguments after the option terminator as data in raw mode' {
    $raw = '-- --proxy-server=after --proxy-bypass-list=after'
    Equal (Inspect-Arguments $raw) "$bypass $server $raw"
}

Scenario 'Honor the same option terminator for a JSON argument array' {
    $tokens = @(ConvertFrom-LauncherArgumentsJson '["--proxy-server=kept","--","--proxy-bypass-list=later"]')
    Equal (Inspect-Arguments '' $tokens) "$bypass --proxy-server=kept -- --proxy-bypass-list=later"
}

Scenario 'Preserve a literal escaped quote before a switch-shaped substring' {
    $raw = '"a \" --proxy-server=quoted" "--proxy-bypass-list=mine"'
    Equal (Inspect-Arguments $raw) "$server $raw"
    Equal @(Split-WindowsArgumentText $raw) @('a " --proxy-server=quoted','--proxy-bypass-list=mine')
}

Scenario 'Parse tabs between options without rewriting their original spacing' {
    $raw = "--wide`t--proxy-server=existing`t--proxy-bypass-list=present"
    Equal (Inspect-Arguments $raw) $raw
    Equal @(Split-WindowsArgumentText $raw) @('--wide','--proxy-server=existing','--proxy-bypass-list=present')
}

Scenario 'Round-trip empty arguments and trailing slashes through the Windows renderer' {
    $tokens = @('','C:\Data Files\A\','one\\','a"b','end \\\','')
    Equal @(Split-WindowsArgumentText (Join-WindowsCommandLineArguments $tokens)) $tokens
    Equal @(Split-WindowsArgumentText '"" ""') @('', '')
}

Scenario 'Do not suppress injection for similarly named switches or embedded equals signs' {
    $raw = '--proxy-server-list=foo --proxy-bypass-list-extra=x --flag=--proxy-server=ignored'
    Equal (Inspect-Arguments $raw) "$bypass $server $raw"
    Equal @(Split-WindowsArgumentText 'one" two" "a""b"') @('one two','a"b')
}
