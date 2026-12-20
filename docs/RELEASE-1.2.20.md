# Release v1.2.20

This closes the v1.2 maintenance round. The release evidence checklist is:

1. Run `Test-Release.ps1 -ExpectedVersion 1.2.20 -RunBothPowerShell`.
2. Create an annotated `v1.2.20` tag only after the tree is clean.
3. Re-run with `-RequireCleanTree -VerifyTag -TagName v1.2.20`.
4. Confirm the three GitHub Actions jobs and the GitHub Release.

These checks validate the repository and its proxy diagnostics; they do not
claim external Antigravity account or provider availability.
