# Offer stricter local selection that requires matching process paths

function Known([string]$Path,[switch]$Strict,[switch]$Explicit,[switch]$Report,[string]$Name='mihomo') {
    $calls = [Collections.Generic.List[int]]::new()
    $endpoint = New-ProxyCandidate '127.0.0.1:8800' local
    function Get-ProxyCandidates { $endpoint }
    function Get-LocalTcpListeners { [pscustomobject]@{LocalAddress='127.0.0.1';LocalPort=8800;OwningProcess=62} }
    function Get-Process { [pscustomobject]@{ProcessName=$Name;Id=62;Path=$Path} }
    function Test-ProxyProtocol {
        $calls.Add(1)
        [pscustomobject]@{Ok=$true;Protocol='http';TransportScheme='http';Code='ok';StatusCode=200;Detail='fixture'}
    }
    $choice = if ($Explicit) { '127.0.0.1:8800' } else { 'Auto' }
    $r = Resolve-LocalProxy -Proxy $choice -RequireOwnerPath:$Strict -AsResult -IncludeDiscoveryReport:$Report
    [pscustomobject]@{Count=$calls.Count;Result=$r;Report=$r.DiscoveryReport}
}

Scenario 'Stop before probing a name-only listener when a path is required' {
    $s = Known '' -Strict -Explicit
    Equal $s.Count 0
    Equal $s.Result.Validation.Reason 'owner_path_required'
    Equal $s.Result.Candidate $null
}

Scenario 'Retain compatibility with unavailable paths under the default policy' {
    $s = Known '' -Explicit
    Equal $s.Count 1
    Equal $s.Result.Validation.OwnerPathVerified $false
    Equal $s.Result.Validation.Ok $true
}

Scenario 'Do not skip the protocol check for an executable with a matching basename' {
    $s = Known 'C:\Fixture\Mihomo.exe' -Strict
    Equal $s.Count 1
    Equal $s.Result.Validation.OwnerPathVerified $true
    Equal $s.Result.Validation.ProtocolCode 'ok'
}

Scenario 'Keep owner mismatches distinct from an unavailable path' {
    $s = Known 'C:\Fixture\unrelated.exe' -Strict -Explicit
    Equal $s.Count 0
    Equal $s.Result.Validation.Reason 'unrecognized_owner'
    Equal $s.Result.Validation.OwnerReason 'executable_name_mismatch'
}

Scenario 'Keep unrecognized executables out of strict and default automatic selection' {
    foreach ($strict in $true,$false) {
        $r = Known 'C:\Fixture\other.exe' -Name 'other' -Strict:$strict
        Equal $r.Result.Candidate $null
        Equal $r.Count 0
    }
}

Scenario 'Reuse negative strict evidence instead of rerunning a more permissive check' {
    $s = Known '' -Strict -Report
    Equal $s.Report.requireOwnerPath $true
    Equal $s.Report.attempts[0].validationReason 'owner_path_required'
    Equal $s.Report.attempts[0].reusedValidation $true
    Equal $s.Count 0
}

Scenario 'Refuse to combine a required local owner with protocol-only explicit mode' {
    Reject { Resolve-LocalProxy -Proxy 'localhost:8080' -RequireOwnerPath -AllowRemoteProxy } 'RequireOwnerPath'
    Equal (Get-LauncherErrorCode 'RequireOwnerPath conflicts with protocol-only mode.') 'owner_policy_conflict'
}

Scenario 'Reject inconsistent owner policies on direct discovery reports' {
    Reject { Get-ProxyDiscoveryReport -Candidates @() -RequireOwnerPath -AllowUnknownOwner } 'RequireOwnerPath'
    Reject { Get-ProxyListenerValidation -Candidate (New-ProxyCandidate 'localhost:8000' test) -RequireOwnerPath -AllowUnknownOwner } 'RequireOwnerPath'
}

Scenario 'Use the strict policy on previously unchecked report entries too' {
    function Get-LocalTcpListeners { [pscustomobject]@{LocalAddress='127.0.0.1';LocalPort=8811;OwningProcess=11} }
    function Get-Process { [pscustomobject]@{Id=11;ProcessName='mihomo';Path=$null} }
    function Test-ProxyProtocol { throw 'unexpected probe' }
    $r = Get-ProxyDiscoveryReport -Candidates @((New-ProxyCandidate 'localhost:8811' test)) -RequireOwnerPath
    Equal $r.rejectedCount 1
    Equal $r.attempts[0].validationReason 'owner_path_required'
    Equal $r.attempts[0].reusedValidation $false
}

Scenario 'Expose policy conflicts through both user-facing JSON commands' {
    $a = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    $s = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $options = @{NoConfig=$true;RequireOwnerPath=$true;AllowRemoteProxy=$true;Proxy='localhost:8080';AsJson=$true}
    $r = & $s -SkipAppCheck @options | ConvertFrom-Json
    Equal $r.requireOwnerPath $true
    Equal $r.proxyErrorCode 'owner_policy_conflict'
    Equal (& $a -ValidateOnly @options | ConvertFrom-Json).errorCode 'owner_policy_conflict'
}
