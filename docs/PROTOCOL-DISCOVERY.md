# Protocol and discovery verification

The launcher treats a proxy candidate as usable only after these layers pass:

1. The endpoint is a supported URL with a valid port and no embedded credentials, path, query, or fragment.
2. Automatic candidates are loopback-only and come from Windows proxy settings, Clash runtime files, or a listener owned by a recognized proxy process.
3. The listener is found through `Get-NetTCPConnection`, with a constrained `netstat.exe` fallback for loopback addresses.
4. The process name and, when accessible, executable filename match the supported proxy-process policy.
5. An HTTP/HTTPS candidate completes HTTP CONNECT, or a SOCKS5 candidate completes the no-auth greeting. Partial TCP reads are handled explicitly.

`-AllowRemoteProxy` only relaxes the loopback/ownership boundary for an explicitly supplied endpoint. It does not skip the protocol handshake. `ProxyProbeTarget` controls the HTTP CONNECT destination host/port and accepts only a hostname or bracketed IPv6 address plus a numeric port.

The source list is retained on each candidate as `Sources`; status JSON additionally includes `proxyListenerValidation`, `proxyProtocolCode`, and the effective probe target. These fields contain diagnostics only and never include proxy credentials or persistent proxy values.
