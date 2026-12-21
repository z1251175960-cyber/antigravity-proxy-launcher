# Require version-matched test counts from each release-gate host

. (Join-Path $root 'scripts\ScenarioEvidence.Common.ps1')
$idx = [pscustomobject]@{version='90.0.10';groups=9;cases=90}
$good = 'LAUNCHER_SCENARIOS={"version":"90.0.10","hostVersion":"5.1.1","series":9,"passed":90,"assertions":310}'

Scenario 'Read the single evidence record from mixed test output without matching surrounding text' {
    $r = Read-ScenarioEvidence @('starting',$good,'finished') $idx 5
    Equal $r.hostVersion '5.1.1'
    Equal $r.series 9
    Equal $r.cases 90
    Equal $r.assertions 310
}

Scenario 'Do not treat a successful human-readable message as a scenario count' {
    Reject { Read-ScenarioEvidence @('All launcher tests passed.') $idx 5 } 'exactly one'
}

Scenario 'Reject repeated evidence even if the records are identical' {
    Reject { Read-ScenarioEvidence @($good,$good) $idx 5 } 'exactly one'
}

Scenario 'Reject an evidence line containing malformed JSON without echoing its contents' {
    Reject { Read-ScenarioEvidence @('LAUNCHER_SCENARIOS=private-fixture') $idx 5 } 'Invalid or mismatched'
}

Scenario 'Reject an earlier version report that happens to have the expected counts' {
    Reject { Read-ScenarioEvidence @($good.Replace('90.0.10','89.0.10')) $idx 5 } 'Invalid or mismatched'
}

Scenario 'Do not let one PowerShell host impersonate the other in the release evidence' {
    Reject { Read-ScenarioEvidence @($good) $idx 7 } 'Invalid or mismatched'
    Equal (Read-ScenarioEvidence @($good.Replace('5.1.1','7.4.0')) $idx 7).cases 90
}

Scenario 'Require the parsed series count as well as the total number of tests' {
    Reject { Read-ScenarioEvidence @($good.Replace('"series":9','"series":1')) $idx 5 } 'Invalid or mismatched'
}

Scenario 'Reject a partial pass count even with many recorded assertions' {
    Reject { Read-ScenarioEvidence @($good.Replace('"passed":90','"passed":89')) $idx 5 } 'Invalid or mismatched'
}

Scenario 'Require at least one assertion per reported case' {
    Reject { Read-ScenarioEvidence @($good.Replace('310','89')) $idx 5 } 'Invalid or mismatched'
}

Scenario 'Do not coerce numeric text or accept missing counters as valid evidence' {
    Reject { Read-ScenarioEvidence @($good.Replace('310','"310"')) $idx 5 } 'Invalid or mismatched'
    Reject { Read-ScenarioEvidence @($good.Replace(',"assertions":310','')) $idx 5 } 'Invalid or mismatched'
}
