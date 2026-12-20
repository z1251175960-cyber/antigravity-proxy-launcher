# Release v1.3.4

Diagnose JSON exposes safe endpoint metadata (scheme, DNS host, port, path
length, and query/fragment flags). It intentionally does not echo the full
endpoint path or query, reducing accidental token leakage in logs.
