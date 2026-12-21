# Let users select a single source for automatic discovery

$realListeners = (Get-Command Get-ActiveProxyCandidates).ScriptBlock
$realEnv = (Get-Command Get-EnvironmentProxyCandidates).ScriptBlock
$seen = [Collections.Generic.List[string]]::new()
function Get-EnvironmentProxyCandidates { $seen.Add('Environment'); New-ProxyCandidate 'localhost:7111' env }
function Get-WindowsProxyCandidates { $seen.Add('Windows'); New-ProxyCandidate 'localhost:7222' windows }
function Get-ClashProxyCandidates { $seen.Add('Clash'); New-ProxyCandidate 'localhost:7333' yaml }
function Get-ActiveProxyCandidates { $seen.Add('Listeners'); New-ProxyCandidate 'localhost:7444' listener }

Scenario 'Read only inherited proxy endpoints when the environment is selected' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Environment)
    Equal @($found.Port) @(7111)
    Equal $seen.ToArray() @('Environment')
}

Scenario 'Use registry discovery without inspecting application runtime files' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Windows)
    Equal @($found.Port) @(7222)
    Equal $seen.ToArray() @('Windows')
}

Scenario 'Select only supported Clash settings and skip listener enumeration' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Clash)
    Equal @($found.Port) @(7333)
    Equal $seen.ToArray() @('Clash')
}

Scenario 'Permit active listener discovery independently of saved settings' {
    $seen.Clear()
    $found = @(Get-ProxyCandidates -DiscoverySource Listeners)
    Equal @($found.Port) @(7444)
    Equal $seen.ToArray() @('Listeners')
}

Scenario 'Keep the default source order stable across all four providers' {
    $seen.Clear()
    $r = @(Get-ProxyCandidates)
    Equal @($r.Port) @(7111,7222,7333,7444)
    Equal $seen.ToArray() @('Environment','Windows','Clash','Listeners')
}

Scenario 'Reject unknown or empty source filters without querying providers' {
    $seen.Clear()
    Reject { Get-ProxyCandidates -DiscoverySource Other } 'DiscoverySource'
    Reject { Get-ProxyCandidates -DiscoverySource '' } 'DiscoverySource'
    Equal $seen.Count 0
}
