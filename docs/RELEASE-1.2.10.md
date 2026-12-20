# Release v1.2.10

The release gate now records `jsonContract: passed` when its cross-version mode
is enabled. The GitHub `release-gate` job enables that mode, so a release
cannot pass without comparing both Windows PowerShell 5.1 and PowerShell 7.
