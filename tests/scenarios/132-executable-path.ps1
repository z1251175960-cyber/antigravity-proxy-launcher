# Fix path disclosure and unsafe executable lookup in explicit app selection

$folder = Join-Path $temp 'fixture [1]'
$null = [IO.Directory]::CreateDirectory($folder)
$file = Join-Path $folder 'Antigravity.exe'

Scenario 'Omit private directory names from missing executable errors' {
    $path = Join-Path $temp 'private-fixture\Antigravity.exe'
    Reject { Find-AntigravityPath $path } 'not found'
    Equal (Get-LauncherErrorCode 'Antigravity.exe not found at the supplied AppPath.') 'app_not_found'
}
