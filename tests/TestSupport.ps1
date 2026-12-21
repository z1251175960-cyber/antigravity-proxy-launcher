# Each test owns a fresh directory; never remove a pre-existing checkout file.
function New-LauncherTestDirectory {
    $path = Join-Path ([IO.Path]::GetTempPath()) ('launcher-test-' + [guid]::NewGuid().ToString('N'))
    return (New-Item -ItemType Directory -Path $path -ErrorAction Stop).FullName
}

function Remove-LauncherTestDirectory([string]$Path) {
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
    $item = Get-Item -LiteralPath $Path -ErrorAction Stop
    if (-not $item.PSIsContainer -or $item.Parent.FullName.TrimEnd('\') -ne $tempRoot -or
        $item.Name -notmatch '^launcher-test-[0-9a-f]{32}$' -or
        ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Unexpected test directory; refusing cleanup.'
    }
    Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
}

function Assert([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERT FAILED: $Message" }
}
