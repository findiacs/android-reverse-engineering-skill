
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps with two-pass execution]
**Learning:** Running multiple `grep` commands across a large directory tree causes significant I/O duplication and performance overhead, as each invocation scans the entire directory tree independently.
**Action:** Use a two-pass architecture for scripts that perform multiple `grep` searches over large directories. First, use `grep -ilE` with a combined regex to cache a list of matching filenames in a temporary file. Second, use `xargs` to pass only those files to individual `grep` commands. This dramatically reduces I/O while preserving native formatting. Always append `/dev/null` as a final argument to `grep` when using `xargs` to ensure filenames are consistently printed in the output.
