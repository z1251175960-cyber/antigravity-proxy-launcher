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

Scenario 'Keep mixed, HTTP and SOCKS priority independent of input order' {
    $r = @(ConvertFrom-ClashListenerSettings "socks-port: 3300`r`nport: 2200`r`nmixed-port: 1100" -FileName verge.yaml)
    Equal @($r.Port) @(1100,2200,3300)
    Equal $r[2].Uri.Scheme 'socks5'
    Equal $r[0].Source 'Clash runtime: verge.yaml/mixed-port'
}

Scenario 'Read quoted decimal values followed by a separated YAML comment' {
    Equal @(Ports "mixed-port : '7890' # ok`nport: `"8123`"`t# ok") @(7890,8123)
}

Scenario 'Skip numeric-looking strings with an attached fragment' {
    Equal @(Ports "port: 7890#fragment`nsocks-port: '8080#note'") @()
}

Scenario 'Ignore nested endpoints, mapping-like comments and unrelated port keys' {
    Equal @(Ports "# port: 1`nproxies:`n  - name: local`n    port: 443`nredir-port: 99`nmixed-port: 88") @(88)
}

Scenario 'Refuse a second YAML document rather than mixing listener settings' {
    Equal @(Ports "---`nport: 7777`n--- # next`nsocks-port: 9999") @()
}

Scenario 'Respect an explicit end marker and allow comments before a document header' {
    Equal @(Ports "# header`n---`nport: 7777`n...`nport: 9999") @(7777)
}

Scenario 'Ignore disabled and out-of-range settings without falling back to text extraction' {
    Equal @(Ports "mixed-port: 0`nport: 65536`nsocks-port: &alias 8181") @()
    Equal @(Ports "mixed-port: 1`nsocks-port: 65535") @(1,65535)
}

Scenario 'Isolate unreadable runtime files and preserve the filename of a later success' {
    $dir = Join-Path $temp 'io.github.clash-verge-rev.clash-verge-rev'
    $null = [IO.Directory]::CreateDirectory($dir)
    [IO.File]::WriteAllBytes((Join-Path $dir 'clash-verge.yaml'),[byte[]]@(255,254,1))
    [IO.File]::WriteAllText((Join-Path $dir 'verge.yaml'),'mixed-port: 8001')
    $r = @(Get-ClashProxyCandidates -AppData $temp)
    Equal $r.Count 1
    Equal $r[0].Source 'Clash runtime: verge.yaml/mixed-port'
    Equal @(Get-ClashProxyCandidates -AppData '') @()
}
