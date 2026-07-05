
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-07-05 - [Optimize grep on large directories]
**Learning:** Running multiple separate grep scans on large codebases causes severe I/O overhead.
**Action:** Use a two-pass caching architecture where one combined grep pattern filters the initial file list, and xargs passes only relevant files to subsequent detailed greps.
