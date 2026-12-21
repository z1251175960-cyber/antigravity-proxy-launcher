function Read-ScenarioEvidence {
    param([string[]]$Lines, $Index, [int]$HostMajor)
    Set-StrictMode -Version Latest
    $prefix = 'LAUNCHER_SCENARIOS='
    $records = @($Lines | Where-Object { $_ -and $_.StartsWith($prefix,[StringComparison]::Ordinal) })
    if ($records.Count -ne 1) { throw 'Expected exactly one scenario evidence record.' }
    try {
        $record = ConvertFrom-Json -InputObject $records[0].Substring($prefix.Length) -ErrorAction Stop
        foreach ($key in 'series','passed','assertions') {
            if ($record.$key -isnot [int] -and $record.$key -isnot [long]) { throw 'numeric field required' }
        }
        if ($record.version -isnot [string] -or $record.version -cne $Index.version -or
            $record.hostVersion -isnot [string] -or ([version]$record.hostVersion).Major -ne $HostMajor -or
            $record.series -ne $Index.groups -or $record.passed -ne $Index.cases -or
            $record.assertions -lt $record.passed) { throw 'evidence does not match the index' }
        return [pscustomobject]@{
            hostVersion = $record.hostVersion
            series = $record.series
            cases = $record.passed
            assertions = $record.assertions
        }
    } catch { throw 'Invalid or mismatched scenario evidence.' }
}
