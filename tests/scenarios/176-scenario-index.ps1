# Audit release notes against executable scenarios without running test code

$check = Join-Path $root 'scripts\Test-ScenarioIndex.ps1'
function Index-Tree {
    $d = Join-Path $temp ([guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory((Join-Path $d 'tests\scenarios'))
    $null = [IO.Directory]::CreateDirectory((Join-Path $d 'docs'))
    $link = '../tests/scenarios/082-example.ps1'
    [IO.File]::WriteAllText((Join-Path $d 'VERSION'),'82.0.2')
    [IO.File]::WriteAllText((Join-Path $d 'tests\scenarios\082-example.ps1'),"throw 'never execute'`nScenario 'first' { Check 1 }`nScenario 'second' { Check 2 }")
    [IO.File]::WriteAllText((Join-Path $d 'CHANGELOG.md'),"## 82.0.1 - date`n## 82.0.2 - date")
    [IO.File]::WriteAllText((Join-Path $d 'docs\SERIES.md'),"[tests]($link)")
    foreach ($j in 1,2) {
        $name = if ($j -eq 1) { 'first' } else { 'second' }
        $note = "# Release v82.0.$j`n**Change:** $name.`n[Executable case $j]($link)`n.\tests\Test-Scenarios.ps1 -Series 82 -CaseNumber $j`n"
        [IO.File]::WriteAllText((Join-Path $d "docs\RELEASE-82.0.$j.md"),$note)
    }
    $d
}
function Edit-IndexFile([string]$Path,[string]$From,[string]$To) {
    [IO.File]::WriteAllText($Path,[IO.File]::ReadAllText($Path).Replace($From,$To))
}

Scenario 'Read two top-level declarations without executing the fixture script' {
    $r = & $check -Root (Index-Tree) -AsJson | ConvertFrom-Json
    Equal $r.groups 1
    Equal $r.cases 2
    Equal $r.releaseNotes 2
    Equal $r.valid $true
}

Scenario 'Require a supported three-part version for the scenario layout' {
    $d = Index-Tree
    foreach ($v in '81.0.10','82.1.1','82.0.0','82.0.11','82.01.0','82.0.02') {
        [IO.File]::WriteAllText((Join-Path $d 'VERSION'),$v)
        Reject { & $check -Root $d } 'scenario release version'
    }
    [IO.File]::WriteAllText((Join-Path $d 'VERSION'),'82.1.0')
    $note = Join-Path $d 'docs\RELEASE-82.1.0.md'
    $release = "# Release v82.1.0`n"
    $anchor = "Scenario baseline: v82.0.10`n"
    foreach ($bad in '', 'Scenario baseline: v81.0.10', 'Scenario baseline: v82.0.2', ($anchor + $anchor)) {
        [IO.File]::WriteAllText($note, $release + $bad)
        Reject { & $check -Root $d } 'Invalid maintenance scenario baseline'
    }
    [IO.File]::WriteAllText($note, "# Release v82.1.1`n" + $anchor)
    Reject { & $check -Root $d } 'Invalid maintenance scenario baseline'
    [IO.File]::WriteAllText($note, $release + $anchor)
    Reject { & $check -Root $d } 'maintenance changelog entry'
    [IO.File]::AppendAllText((Join-Path $d 'CHANGELOG.md'), "`n## 82.1.0 - date`n")
    Reject { & $check -Root $d } 'Unexpected scenario count'
    [IO.File]::AppendAllText((Join-Path $d 'CHANGELOG.md'), "## 82.1.0 - duplicate`n")
    Reject { & $check -Root $d } 'maintenance changelog entry'
}

Scenario 'Refuse two files claiming the same numeric group' {
    $d = Index-Tree
    [IO.File]::WriteAllText((Join-Path $d 'tests\scenarios\082-second.ps1'),'x')
    Reject { & $check -Root $d } 'duplicate scenario series'
}

Scenario 'Check that the series catalog actually links the script' {
    $d = Index-Tree
    [IO.File]::WriteAllText((Join-Path $d 'docs\SERIES.md'),'[tests](old.ps1)')
    Reject { & $check -Root $d } 'Missing scenario link'
}

Scenario 'Ignore text in comments and strings instead of counting it as executable code' {
    $d = Index-Tree
    Edit-IndexFile (Join-Path $d 'tests\scenarios\082-example.ps1') "Scenario 'second'" "# Scenario 'second'"
    Reject { & $check -Root $d } 'Unexpected scenario count'
}

Scenario 'Reject duplicate names even when their assertion bodies differ' {
    $d = Index-Tree
    Edit-IndexFile (Join-Path $d 'tests\scenarios\082-example.ps1') "'second'" "'first'"
    Reject { & $check -Root $d } 'duplicate scenario declaration'
}

Scenario 'Reject a duplicated changelog heading without relying on substring counts' {
    $d = Index-Tree
    [IO.File]::AppendAllText((Join-Path $d 'CHANGELOG.md'),"`n## 82.0.1 - again")
    Reject { & $check -Root $d } 'duplicate changelog entry'
}

Scenario 'Check the exact replay command and its case number' {
    $d = Index-Tree
    Edit-IndexFile (Join-Path $d 'docs\RELEASE-82.0.1.md') '-CaseNumber 1' '-CaseNumber 10'
    Reject { & $check -Root $d } 'Inconsistent scenario'
}

Scenario 'Catch drift between a release note and the scenario name it documents' {
    $d = Index-Tree
    Edit-IndexFile (Join-Path $d 'docs\RELEASE-82.0.2.md') 'second.' 'wrong.'
    Reject { & $check -Root $d } 'Inconsistent scenario'
}

Scenario 'Audit the real source tree through the current version rather than a fixed count' {
    $r = & $check -Root $root
    $v = [version](Get-LauncherVersion $root)
    $lastCount = if ($v.Minor -eq 0) { $v.Build } else { 10 }
    Equal $r.cases ((($v.Major-82)*10)+$lastCount)
    Equal $r.version $v.ToString()
    Equal $r.groups ($v.Major-81)
    Equal $r.releaseNotes $r.cases
}
