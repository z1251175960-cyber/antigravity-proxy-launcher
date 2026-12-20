# Release v1.3.1

Explicit proxy validation errors now retain the protocol code and detail when
the listener is present but rejects the handshake. The legacy messages for a
missing listener or unknown owner remain stable for existing callers.
