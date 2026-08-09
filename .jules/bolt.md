
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-08-09 - [Optimize grep architecture for find-api-calls.sh]
**Learning:** Running multiple separate `grep` commands with directory recursion across large numbers of source files introduces massive file I/O overhead.
**Action:** Implement a two-pass architecture: use a single combined case-insensitive `grep -rilZE` pass to cache matching files into a temporary file, then use `xargs -0 grep` to perform the specific individual searches only on the subset of files known to contain matches.
