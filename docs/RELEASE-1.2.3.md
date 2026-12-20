# Release v1.2.3

Protocol diagnostics now retain the HTTP response status code through listener
validation, discovery reports, and status JSON. SOCKS5 and connection failures
use a JSON null because they have no HTTP status line.
