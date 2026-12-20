# Release v1.2.6

The regression suite now verifies both manifest modes: the default reproducible
manifest has no timestamp, while `-IncludeGeneratedAtUtc` produces an explicit
UTC timestamp and marks the result non-deterministic.
