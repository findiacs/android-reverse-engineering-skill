
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-16 - [Optimize multiple greps in bash with two-pass architecture]
**Learning:** Running many individual `grep -r` commands on a large directory is highly I/O intensive and scales poorly.
**Action:** Use a two-pass architecture. Collect all regex patterns, run a single `grep -rilZE` with the combined regex to cache matching files, and then use `xargs -0 grep` on those cached files. This drastically reduces I/O while preserving native formatting and context flags.
