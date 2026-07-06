
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps across directories]
**Learning:** Running many independent `grep` commands over a large directory structure is highly inefficient because it incurs excessive I/O overhead by traversing and reading files repeatedly.
**Action:** Use a two-pass architecture. First, execute a single `grep -rilZE` pass with a combined regex pattern to identify and cache all matching files. Second, utilize `xargs -0 grep ... /dev/null` to execute specific patterns only on the cached subset of files. This minimizes I/O while preserving expected grep output.
