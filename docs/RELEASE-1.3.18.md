# Release v1.3.18

`Test-JsonContract.ps1` now walks nested JSON objects and arrays and compares
their normalized paths across Windows PowerShell 5.1 and PowerShell 7. This
detects drift below the top-level schema while remaining value-independent.
