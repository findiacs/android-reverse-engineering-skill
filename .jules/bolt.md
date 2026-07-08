
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize directory-wide multi-pattern greps via two-pass cache]
**Learning:** Running many individual `grep` searches recursively over large directories (like decompiled source trees) results in massive redundant file I/O and process overhead.
**Action:** Implement a two-pass grep architecture. Pass 1 uses `grep -rilZE` with a combined regex pattern to perform a single directory scan, caching matching filenames. Pass 2 uses `xargs -0` on the cached files to execute individual `grep` patterns, drastically reducing I/O while preserving specific output formatting.
