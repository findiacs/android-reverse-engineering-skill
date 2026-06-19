
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple sequential grep scans]
**Learning:** Running multiple `grep` scans sequentially over a large set of files scales poorly (O(n * m) where n is files and m is number of patterns).
**Action:** Implement a two-pass "regex cache" architecture for bash script I/O operations. In the first pass, collect all patterns and execute a single recursive `grep -ilE` to find matching files. In the second pass, use `xargs` to pipe only the narrowed down list of matching files to individual `grep` commands for proper output formatting.
