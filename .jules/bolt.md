
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-16 - [Optimize grep searches with two-pass architecture]
**Learning:** Running multiple independent grep commands over a large directory tree causes significant I/O overhead.
**Action:** Use a two-pass architecture: first, run a single `grep -ilE` with a combined regex to cache matching filenames in a temporary file, then use `xargs` to run individual greps only on those files, reducing I/O while preserving native formatting.
