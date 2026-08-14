
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-08-14 - Optimize multiple grep searches with two-pass architecture
**Learning:** Running multiple `grep -r` commands on the same large directory is extremely I/O intensive, especially in bash scripts analyzing decompiled source code.
**Action:** Implement a two-pass grep architecture: use a single `grep -rilZE` to cache matching filenames in a temporary file (using a combined regex pattern), and then use `xargs -0 grep` to pass only the matching files to subsequent specific grep searches. This significantly reduces I/O while preserving native formatting.
