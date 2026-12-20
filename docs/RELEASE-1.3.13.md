# Release v1.3.13

Release-manifest tests now reject absolute, backslash-based, parent-traversal,
and newline-containing paths. They also independently recompute the manifest
content digest using the documented LF-delimited canonical form.
