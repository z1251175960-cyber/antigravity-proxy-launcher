# Provide an editor schema and a complete copyable profile

$schemaPath = Join-Path $root 'launcher.schema.json'
$sampleFile = Join-Path $root 'launcher.example.json'
$schemaText = [IO.File]::ReadAllText($schemaPath)
$schemaDoc = $schemaText | ConvertFrom-Json
$keys = $schemaDoc.properties
$builtIn = Read-LauncherConfig -Path ''

Scenario 'Describe exactly the known configuration keys in runtime order' {
    Equal $schemaDoc.type 'object'
    Equal $schemaDoc.additionalProperties $false
    Equal @($keys.PSObject.Properties.Name) @($builtIn.PSObject.Properties.Name)
}
