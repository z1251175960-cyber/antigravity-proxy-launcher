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
