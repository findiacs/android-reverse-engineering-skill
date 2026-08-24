
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-11-20 - [Optimize repetitive grep on large directories]
**Learning:** Running multiple recursive `grep` scans across large source directories is extremely slow due to redundant disk I/O, especially when most files do not contain relevant patterns.
**Action:** When a script needs to run many `grep` searches over the same directory structure, build a combined regular expression of all search patterns and use it in a single initial `grep -rilZ` pass. Cache this file list and pipe it to `xargs -0 grep` for the individual specific pattern searches. This dramatically reduces disk I/O and speeds up execution significantly.
