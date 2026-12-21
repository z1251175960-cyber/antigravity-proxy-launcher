# Fix host-dependent JSON argument parsing

function Reject-Arguments([string]$Text) {
    Reject { ConvertFrom-LauncherArgumentsJson -Json $Text } '^ArgumentsJson'
}

Scenario 'Reject single-quoted strings on Windows PowerShell' {
    Reject-Arguments "['private-fixture']"
}

Scenario 'Reject a trailing comma even if the host JSON reader tolerates it' {
    Reject-Arguments '["private-fixture",]'
}

Scenario 'Reject comments between values and after the closing bracket' {
    Reject-Arguments '["x",/*private-fixture*/"y"]'
    Reject-Arguments '["x"]//private-fixture'
}

Scenario 'Preserve literal date syntax and its original timezone spelling' {
    Equal @(ConvertFrom-LauncherArgumentsJson '["\/Date(0)\/","2027-03-01T04:05:00+03:00"]') @('/Date(0)/','2027-03-01T04:05:00+03:00')
}

Scenario 'Decode the JSON escape alphabet without interpreting a second escape layer' {
    Equal @(ConvertFrom-LauncherArgumentsJson '["a\\b\"c\/d","\b\f\r\n\t","\\u0041"]') @('a\b"c/d', "`b`f`r`n`t", '\u0041')
    Reject-Arguments '["\v"]'
}

Scenario 'Reject isolated surrogate halves without echoing the original argument' {
    Reject-Arguments '["private-fixture\udc00"]'
    Reject-Arguments '["\ud800x"]'
}

Scenario 'Preserve valid surrogate pairs together with non-ASCII BMP code points' {
    $emoji = [char]::ConvertFromUtf32(0x1f680)
    Equal @(ConvertFrom-LauncherArgumentsJson '["\ud83d\ude80","\u4e2d"]') @($emoji, [string][char]0x4e2d)
}

Scenario 'Reject unescaped controls but preserve escaped tabs in a string' {
    Reject-Arguments ('["a' + [char]1 + 'b"]')
    Equal @(ConvertFrom-LauncherArgumentsJson '["\t",""]') @("`t",'')
}

Scenario 'Accept JSON spaces and line breaks but not a non-breaking delimiter' {
    Equal @(ConvertFrom-LauncherArgumentsJson ("`r`n[" + ' "abc"' + "`t,`n" + '"def"] ')) @('abc','def')
    Reject-Arguments ('["x",' + [char]160 + '"y"]')
}

Scenario 'Bound an oversized argument document before tokenization' {
    Reject-Arguments ('["' + ('x' * 1048576) + '"]')
    Equal @(ConvertFrom-LauncherArgumentsJson ('["' + ('a' * 5000) + '"]')) @(('a' * 5000))
}
