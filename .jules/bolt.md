
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2026-08-31 - [Optimize multi-grep on large directories]
**Learning:** Running multiple separate `grep` commands sequentially across an entire large source directory causes immense I/O overhead.
**Action:** Use a two-pass architecture: build a combined regex and run a single `grep -rilZE` to cache matching filenames, then pass those files to individual specific searches using `xargs -0 grep`.
