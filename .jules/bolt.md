
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-07-24 - Optimize grep in bash scripts
**Learning:** Repeatedly running grep over large directories is I/O intensive.
**Action:** Use a two-pass architecture: collect patterns, use a single `grep -rilZE` to cache matching files, then run individual greps using `xargs -0 grep` to significantly reduce directory scanning overhead.
