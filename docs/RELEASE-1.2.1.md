# Release v1.2.1

This release adds an offline HTTP `407` fixture and maps authentication
rejection to `proxy_auth_required` without accepting or storing credentials.

Verification is performed by `tests/Test-Launcher.ps1` under both Windows
PowerShell 5.1 and PowerShell 7.
