# Fix candidate metadata leaking across independent discovery calls

function Endpoint([string]$Source, [string]$Value = 'http://localhost:80') {
    New-ProxyCandidate -Value $Value -Source $Source
}

Scenario 'Merge evidence without rewriting a shared input candidate' {
    $a = Endpoint 'a'
    $b = Endpoint 'b'
    $r = Merge-ProxyCandidates @($a,$b)
    Equal $r.Sources @('a','b')
    Equal $a.Sources @('a')
    Equal $b.Sources @('b')
    Check (-not [object]::ReferenceEquals($a,$r))
}

Scenario 'Prevent mutable output arrays from feeding back into an inventory snapshot' {
    $a = Endpoint 'one'
    $r = Merge-ProxyCandidates @($a)
    $r.Sources[0] = 'changed'
    $r.Source = 'new'
    Equal $a.Source 'one'
    Equal $a.Sources @('one')
}

Scenario 'Keep independent reports free from previously observed sources' {
    $a = Endpoint 'first'
    $null = Merge-ProxyCandidates @($a,(Endpoint 'old'))
    $r = Merge-ProxyCandidates @($a,(Endpoint 'current'))
    Equal $r.Sources @('first','current')
}

Scenario 'Preserve compound observations once each in first-seen order' {
    $a = Endpoint 'a'
    $a.Sources = @('b','b','a','c')
    $b = Endpoint 'b'
    $b.Sources = @('c','d')
    Equal (Merge-ProxyCandidates @($a,$b)).Sources @('a','b','c','d')
}

Scenario 'Treat absent candidates and blank provenance as missing evidence' {
    $a = Endpoint 'file'
    $a.Sources = @($null,'','  ','backup')
    Equal (Merge-ProxyCandidates @($null,$a,$null)).Sources @('file','backup')
    Equal @(Merge-ProxyCandidates @()) @()
}

Scenario 'Canonicalize compressed and expanded IPv6 references into one entry' {
    $r = @(Merge-ProxyCandidates @((Endpoint a 'http://[::1]:80'),(Endpoint b 'http://[0:0:0:0:0:0:0:1]:80/')))
    Equal $r.Count 1
    Equal $r[0].Sources @('a','b')
}

Scenario 'Keep different transport schemes at one address distinct' {
    $all = foreach ($s in 'https','http','socks5h','socks5') { Endpoint $s ($s+'://localhost:1080') }
    $r = @(Merge-ProxyCandidates $all)
    Equal @($r | ForEach-Object { $_.Uri.Scheme }) @('https','http','socks5h','socks5')
}

Scenario 'Do not reorder interleaved candidate evidence by port or source name' {
    $x = Endpoint z 'localhost:999'
    $r = @(Merge-ProxyCandidates @($x,(Endpoint a),(Endpoint b 'localhost:999')))
    Equal @($r.Port) @(999,80)
    Equal $r[0].Source 'z'
    Equal $r[0].Sources @('z','b')
}

Scenario 'Preserve caller metadata on the first occurrence without aliasing its label array' {
    $a = Endpoint one
    $a | Add-Member NoteProperty observed 42
    $r = Merge-ProxyCandidates @($a,(Endpoint two))
    Equal $r.observed 42
    Check (-not [object]::ReferenceEquals($a.Sources,$r.Sources))
}

Scenario 'Keep repeated source batches idempotent for a large inventory' {
    $all = @(foreach ($i in 1..64) { Endpoint "source-$i" })
    $r = Merge-ProxyCandidates ($all + $all + $all)
    Equal $r.Sources.Count 64
    Equal $r.Sources[63] 'source-64'
    Equal (Merge-ProxyCandidates @($r,$r)).Sources $r.Sources
}
