[CmdletBinding()]
param([string]$Root = (Split-Path $PSScriptRoot -Parent), [switch]$AsJson)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$Root = (Get-Item -LiteralPath $Root -Force).FullName
$version = [IO.File]::ReadAllText((Join-Path $Root 'VERSION')).Trim()
if ($version -cnotmatch '\A([1-9][0-9]{1,3})\.0\.([1-9]|10)\z' -or [int]$Matches[1] -lt 82) {
    throw 'Expected a scenario release version (82.0.1 or later).'
}
$last = [int]$Matches[1]
$lastCount = [int]$Matches[2]
$groups = @{}
foreach ($file in (Get-ChildItem -LiteralPath (Join-Path $Root 'tests\scenarios') -Force -File -Filter '*.ps1')) {
    if ($file.Name -cnotmatch '^([0-9]{3,4})-([a-z0-9-]+)\.ps1\z') { throw 'Unexpected scenario filename.' }
    $number = [int]$Matches[1]
    if ($number -lt 82 -or $number -gt $last -or $groups.ContainsKey($number) -or
        $Matches[1] -cne $number.ToString('000',[Globalization.CultureInfo]::InvariantCulture)) {
        throw 'Unexpected or duplicate scenario series.'
    }
    $groups[$number] = $file
}
$changes = [IO.File]::ReadAllText((Join-Path $Root 'CHANGELOG.md'))
$headings = @{}
foreach ($entry in [regex]::Matches($changes,'(?m)^## ([0-9]+\.0\.[0-9]+) - ')) {
    $key = $entry.Groups[1].Value
    $headings[$key] = 1 + [int]$headings[$key]
}
$catalog = [IO.File]::ReadAllText((Join-Path $Root 'docs\SERIES.md'))
$count = 0
for ($series = 82; $series -le $last; $series++) {
    if (-not $groups.ContainsKey($series)) { throw "Missing scenario group $series." }
    $file = $groups[$series]
    $link = '../tests/scenarios/' + $file.Name
    if (-not $catalog.Contains("($link)")) { throw "Missing scenario link for series $series." }
    # Parse only top-level declarations. Do not import the test or run fixtures.
    $tokens = $errors = $null
    $tree = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw "Invalid scenario script in group $series." }
    $names = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($line in $tree.EndBlock.Statements) {
        if ($line -isnot [Management.Automation.Language.PipelineAst]) { continue }
        $command = $line.PipelineElements[0]
        if ($command -isnot [Management.Automation.Language.CommandAst] -or $command.GetCommandName() -ine 'Scenario') { continue }
        $elements = $command.CommandElements
        if ($line.PipelineElements.Count -ne 1 -or $elements.Count -ne 3 -or
            $elements[1] -isnot [Management.Automation.Language.StringConstantExpressionAst] -or
            $elements[2] -isnot [Management.Automation.Language.ScriptBlockExpressionAst] -or
            -not $elements[2].ScriptBlock.EndBlock.Statements.Count -or -not $names.Add($elements[1].Value)) {
            throw "Invalid or duplicate scenario declaration in group $series."
        }
        $caseNumber = $names.Count
        $id = "$series.0.$caseNumber"
        if ($headings[$id] -ne 1) { throw "Missing or duplicate changelog entry $id." }
        $docPath = Join-Path $Root "docs\RELEASE-$id.md"
        if (-not [IO.File]::Exists($docPath)) { throw "Missing release note $id." }
        $doc = [IO.File]::ReadAllText($docPath).Replace("`r`n","`n")
        if (-not $doc.StartsWith("# Release v$id`n",[StringComparison]::Ordinal) -or
            -not $doc.Contains(':** ' + $elements[1].Value + '.') -or
            -not $doc.Contains("[Executable case $caseNumber]($link)") -or
            -not $doc.Contains(".\tests\Test-Scenarios.ps1 -Series $series -CaseNumber $caseNumber`n")) {
            throw "Inconsistent scenario reference in release note $id."
        }
        $count++
    }
    $expected = if ($series -eq $last) { $lastCount } else { 10 }
    if ($names.Count -ne $expected) { throw "Unexpected scenario count in group $series." }
}
$summary = [pscustomobject]@{
    version = $version
    valid = $true
    firstSeries = 82
    lastSeries = $last
    groups = $groups.Count
    cases = $count
    releaseNotes = $count
}
if ($AsJson) { $summary | ConvertTo-Json -Compress } else { $summary }
