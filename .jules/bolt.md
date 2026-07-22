
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize multiple greps over large directories]
**Learning:** Running multiple `grep` commands sequentially over a large directory causes significant I/O overhead by reading the same files multiple times.
**Action:** Use a two-pass architecture for large directory scans. First, compile a combined regex to do a single pass with `grep -iE -rlZ` to identify matching files. Second, use `xargs -0 grep` against only those cached matching files to reduce disk I/O while preserving original tool output formatting. Pass `/dev/null` as an argument to `xargs` to ensure `grep` always prefixes matching file names.
