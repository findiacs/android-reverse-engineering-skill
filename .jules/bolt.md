
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2025-02-12 - [Two-pass grep architecture for I/O performance]
**Learning:** Running multiple separate `grep` commands over large directories with sparse matches incurs a massive I/O and process overhead since each file is re-read for every search pattern.
**Action:** Use a two-pass architecture. First, collect all search patterns into a single combined regex and run a case-insensitive `grep -ilZE` to generate a cache of matching filenames. Then, execute the individual `grep` searches passing only the cached files via `xargs -0 grep`.
