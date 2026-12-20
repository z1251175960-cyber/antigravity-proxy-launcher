# Release v1.3.5

Wrapped configuration errors that contain `ProxyProbeTarget` now consistently
map to `probe_target_invalid` instead of being swallowed by the generic
`configuration_invalid` code.
