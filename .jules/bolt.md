## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Refactor grep searches for performance]
**Learning:** Executing multiple `grep` operations across a large directory tree involves significant redundant file system traversal and I/O overhead.
**Action:** Implement a two-pass architecture. First, use `grep -rilZE` with a combined regex pattern to cache a list of matching filenames in a temporary file. Second, use `xargs -0` to pass only those specific files to individual `grep` commands for detailed extraction, drastically reducing execution time by avoiding repeated full directory scans.
