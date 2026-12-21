# Read unambiguous Clash listener definitions across line-ending formats

function Ports([string]$Text) {
    ConvertFrom-ClashListenerSettings -Text $Text | ForEach-Object { $_.Port }
}

Scenario 'Do not select a stale duplicate port when another listener key remains usable' {
    Equal @(Ports "port: 1111`nport: 2222`nsocks-port: 3333") @(3333)
}

Scenario 'Support CR-only runtime files without treating a comment as the next line' {
    Equal @(Ports "port: 2222 # first`rmixed-port: 1111`rsocks-port: 3333") @(1111,2222,3333)
}
