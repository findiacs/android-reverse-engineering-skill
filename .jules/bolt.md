
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Minimize I/O Overhead with Two-Pass Grep]
**Learning:** Running multiple `grep -r` commands on a large directory to search for different patterns sequentially results in significant I/O overhead due to redundant full directory scans.
**Action:** Implement a two-pass `grep` architecture. In the first pass, collect all target patterns into a combined regex and run a single `grep -rilZE` to cache matching file paths. In the second pass, iterate through the individual searches but execute them only against the cached files using `xargs -0`. Remember to pass `/dev/null` as an argument to `grep` in `xargs` to ensure consistent file name prefixing in the output even when only a single file is processed.
